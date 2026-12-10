#!/bin/sh
# Hey Programming Language one-line installer for macOS and Linux.
# Usage:
#   curl -fsSL https://jayteesf.com/install.sh | sh
#   sh install.sh [--version VER] [--prefix DIR] [--from-dir DIR] [--targets CSV] [--no-modify-path]

set -eu

HEY_DEFAULT_VERSION="0.99.619a"
HEY_DEFAULT_BASE_URL="https://github.com/JayTeeSF/hey/releases/download"

usage() {
  cat <<'EOF'
Hey Language Installer (macOS & Linux)

Usage:
  install.sh [OPTIONS]

Options:
  --version VER       Hey version to install (default: 0.99.619a)
  --prefix DIR        Installation root (default: ~/.hey)
  --from-dir DIR      Install from a local release directory (offline/CI mode)
  --base-url URL      Release download base URL
  --targets CSV       Comma-separated extra cross-compile targets to install
  --no-modify-path    Do not modify shell rc files (~/.zshrc, ~/.bashrc, ~/.profile)
  -h, --help          Show this help message
EOF
}

say() {
  printf 'hey-install: %s\n' "$*"
}

die() {
  printf 'hey-install: error: %s\n' "$*" >&2
  exit 1
}

detect_target() {
  os=$(uname -s 2>/dev/null || echo unknown)
  arch=$(uname -m 2>/dev/null || echo unknown)
  case "$os" in
    Darwin)
      case "$arch" in
        arm64|aarch64) echo "darwin-arm64" ;;
        x86_64|amd64)  echo "darwin-x64" ;;
        *) die "unsupported macOS architecture: $arch" ;;
      esac
      ;;
    Linux)
      case "$arch" in
        x86_64|amd64)  echo "linux-x64" ;;
        arm64|aarch64) echo "linux-arm64" ;;
        *) die "unsupported Linux architecture: $arch" ;;
      esac
      ;;
    *)
      die "unsupported operating system: $os (use install.ps1 on Windows)"
      ;;
  esac
}

download_file() {
  url=$1
  dest=$2
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL --retry 3 -o "$dest" "$url"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$dest" "$url"
  else
    die "neither curl nor wget is available for downloading $url"
  fi
}

sha256_file() {
  file=$1
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$file" | awk '{print tolower($1)}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$file" | awk '{print tolower($1)}'
  else
    die "SHA-256 tool unavailable (need sha256sum or shasum)"
  fi
}

lookup_expected_sha256() {
  sums_file=$1
  artifact_name=$2
  awk -v target="$artifact_name" '
    {
      hash = tolower($1)
      name = $2
      sub(/^\*/, "", name)
      sub(/^\.\//, "", name)
      if (name == target) {
        print hash
        exit 0
      }
    }
  ' "$sums_file"
}

atomic_symlink() {
  target_path=$1
  link_path=$2
  link_dir=$(dirname "$link_path")
  mkdir -p "$link_dir"
  tmp_link="${link_path}.tmp.$$"
  rm -f "$tmp_link"
  ln -s "$target_path" "$tmp_link"
  mv -f "$tmp_link" "$link_path"
}

detect_shell_rc() {
  home_dir=$1
  user_shell=${SHELL:-}
  case "$user_shell" in
    */zsh)
      printf '%s\n' "$home_dir/.zshrc"
      ;;
    */bash)
      if [ "$(uname -s 2>/dev/null || echo '')" = "Darwin" ] && [ -f "$home_dir/.bash_profile" ]; then
        printf '%s\n' "$home_dir/.bash_profile"
      else
        printf '%s\n' "$home_dir/.bashrc"
      fi
      ;;
    *)
      printf '%s\n' "$home_dir/.profile"
      ;;
  esac
}

update_shell_path() {
  prefix_bin=$1
  rc_file=$(detect_shell_rc "$HOME")
  mkdir -p "$(dirname "$rc_file")"
  touch "$rc_file"
  if grep -F "$prefix_bin" "$rc_file" >/dev/null 2>&1; then
    say "PATH already configured in $rc_file"
    return 0
  fi
  {
    printf '\n# Hey programming language\n'
    printf 'export PATH="%s:$PATH"\n' "$prefix_bin"
  } >> "$rc_file"
  say "added $prefix_bin to PATH in $rc_file"
}

main() {
  version=""
  prefix="${HOME:-.}/.hey"
  from_dir=""
  base_url="$HEY_DEFAULT_BASE_URL"
  targets_csv=""
  modify_path=1

  while [ "$#" -gt 0 ]; do
    case "$1" in
      --version)
        [ "$#" -ge 2 ] || die "--version requires a value"
        version=$2
        shift 2
        ;;
      --version=*)
        version=${1#--version=}
        shift
        ;;
      --prefix)
        [ "$#" -ge 2 ] || die "--prefix requires a value"
        prefix=$2
        shift 2
        ;;
      --prefix=*)
        prefix=${1#--prefix=}
        shift
        ;;
      --from-dir)
        [ "$#" -ge 2 ] || die "--from-dir requires a value"
        from_dir=$2
        shift 2
        ;;
      --from-dir=*)
        from_dir=${1#--from-dir=}
        shift
        ;;
      --base-url)
        [ "$#" -ge 2 ] || die "--base-url requires a value"
        base_url=$2
        shift 2
        ;;
      --base-url=*)
        base_url=${1#--base-url=}
        shift
        ;;
      --targets)
        [ "$#" -ge 2 ] || die "--targets requires a value"
        targets_csv=$2
        shift 2
        ;;
      --targets=*)
        targets_csv=${1#--targets=}
        shift
        ;;
      --no-modify-path)
        modify_path=0
        shift
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      *)
        die "unknown option: $1 (try --help)"
        ;;
    esac
  done

  target=$(detect_target)

  if [ -z "$version" ]; then
    if [ -n "$from_dir" ]; then
      matched=""
      for cand in "$from_dir"/hey-*-"${target}".tar.gz; do
        if [ -f "$cand" ]; then
          matched=$(basename "$cand")
          break
        fi
      done
      if [ -n "$matched" ]; then
        tmp_v=${matched#hey-}
        version=${tmp_v%-"${target}".tar.gz}
      else
        version="$HEY_DEFAULT_VERSION"
      fi
    else
      version="$HEY_DEFAULT_VERSION"
    fi
  fi

  archive_name="hey-${version}-${target}.tar.gz"
  tmp_dir=$(mktemp -d "${TMPDIR:-/tmp}/hey-install.XXXXXX")
  trap 'rm -rf "$tmp_dir"' EXIT HUP INT TERM

  archive_file="$tmp_dir/$archive_name"
  sums_file="$tmp_dir/SHA256SUMS"

  say "installing Hey v${version} (${target}) into ${prefix}"

  if [ -n "$from_dir" ]; then
    [ -d "$from_dir" ] || die "--from-dir does not exist: $from_dir"
    [ -f "$from_dir/$archive_name" ] || die "archive not found in --from-dir: $from_dir/$archive_name"
    [ -f "$from_dir/SHA256SUMS" ] || die "SHA256SUMS not found in --from-dir: $from_dir/SHA256SUMS"
    cp "$from_dir/$archive_name" "$archive_file"
    cp "$from_dir/SHA256SUMS" "$sums_file"
  else
    release_url="${base_url}/v${version}"
    say "downloading ${release_url}/${archive_name}"
    download_file "${release_url}/${archive_name}" "$archive_file"
    download_file "${release_url}/SHA256SUMS" "$sums_file"
  fi

  expected_sha=$(lookup_expected_sha256 "$sums_file" "$archive_name")
  [ -n "$expected_sha" ] || die "SHA256SUMS does not contain an entry for ${archive_name}"
  actual_sha=$(sha256_file "$archive_file")
  if [ "$actual_sha" != "$expected_sha" ]; then
    die "SHA-256 checksum mismatch for ${archive_name} (expected ${expected_sha}, got ${actual_sha})"
  fi
  say "verified SHA-256 (${actual_sha})"

  toolchains_dir="$prefix/toolchains"
  mkdir -p "$toolchains_dir" "$prefix/bin"
  stage_dir="$toolchains_dir/.stage.$$"
  rm -rf "$stage_dir"
  mkdir -p "$stage_dir"

  tar -xzf "$archive_file" -C "$stage_dir"

  extracted_root="$stage_dir/hey-${version}-${target}"
  if [ ! -d "$extracted_root" ]; then
    if [ -x "$stage_dir/bin/hey" ]; then
      extracted_root="$stage_dir"
    else
      die "unexpected archive layout: missing hey-${version}-${target}/bin/hey"
    fi
  fi

  install_dir="$toolchains_dir/$version"
  rm -rf "$install_dir"
  mv "$extracted_root" "$install_dir"
  rm -rf "$stage_dir"

  atomic_symlink "toolchains/$version" "$prefix/current"
  for tool in hey hey-compile hey-package hey-packager hey-install; do
    if [ -x "$install_dir/bin/$tool" ]; then
      atomic_symlink "../current/bin/$tool" "$prefix/bin/$tool"
    fi
  done

  if [ -n "$targets_csv" ]; then
    old_ifs=$IFS
    IFS=,
    for extra_t in $targets_csv; do
      IFS=$old_ifs
      if [ -n "$extra_t" ]; then
        if [ -n "$from_dir" ] && [ -f "$from_dir/hey-target-${version}-${extra_t}.tar.gz" ]; then
          "$prefix/bin/hey" target add "$extra_t" --from-archive "$from_dir/hey-target-${version}-${extra_t}.tar.gz"
        else
          "$prefix/bin/hey" target add "$extra_t"
        fi
      fi
      IFS=,
    done
    IFS=$old_ifs
  fi

  if [ "$modify_path" -eq 1 ]; then
    update_shell_path "$prefix/bin"
  fi

  say "running hey doctor"
  "$prefix/bin/hey" doctor

  say "installation complete: $prefix/bin/hey"
}

main "$@"
