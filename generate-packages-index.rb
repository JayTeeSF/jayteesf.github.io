#!/usr/bin/env ruby
# frozen_string_literal: true

require "cgi"
require "json"
require "pathname"
require "time"

class PackagesIndex
  LINKABLE_EXTENSIONS = %w[.md .html].freeze

  def initialize(packages_dir, generated_at:)
    @packages_dir = Pathname(packages_dir).expand_path
    @output_path = @packages_dir.join("index.html")
    @generated_at = generated_at
    @registry = load_registry
  end

  def generate
    validate_packages_dir!
    output_path.write(render_page)
    puts "Generated #{output_path}"
  end

  private

  attr_reader :packages_dir, :output_path, :generated_at, :registry

  def validate_packages_dir!
    return if packages_dir.directory?

    abort "Packages directory does not exist: #{packages_dir}"
  end

  def load_registry
    registry_path = packages_dir.join("registry-v1.json")
    return {} unless registry_path.file?

    data = JSON.parse(registry_path.read(encoding: "UTF-8"))
    data.fetch("packages", {})
  end

  def digit?(character)
    character >= "0" && character <= "9"
  end

  def digit_run(value, start)
    finish = start
    finish += 1 while finish < value.length && digit?(value[finish])
    [value[start...finish], finish]
  end

  def trim_leading_zeroes(value)
    index = 0
    index += 1 while index + 1 < value.length && value[index] == "0"
    value[index..]
  end

  def compare_digit_runs(left, right)
    normalized_left = trim_leading_zeroes(left)
    normalized_right = trim_leading_zeroes(right)

    comparison = normalized_left.length <=> normalized_right.length
    return comparison unless comparison.zero?

    comparison = normalized_left <=> normalized_right
    return comparison unless comparison.zero?

    left.length <=> right.length
  end

  def compare_paths(left, right)
    folded_left = left.downcase
    folded_right = right.downcase
    left_index = 0
    right_index = 0

    while left_index < folded_left.length && right_index < folded_right.length
      left_character = folded_left[left_index]
      right_character = folded_right[right_index]

      if digit?(left_character) && digit?(right_character)
        left_run, left_index = digit_run(folded_left, left_index)
        right_run, right_index = digit_run(folded_right, right_index)
        comparison = compare_digit_runs(left_run, right_run)
        return comparison unless comparison.zero?
      else
        comparison = left_character <=> right_character
        return comparison unless comparison.zero?

        left_index += 1
        right_index += 1
      end
    end

    comparison = folded_left.length <=> folded_right.length
    return comparison unless comparison.zero?

    left <=> right
  end

  def sorted_unique(paths)
    paths.uniq.sort { |left, right| compare_paths(left.to_s, right.to_s) }
  end

  def package_directories
    dirs = packages_dir
      .children
      .select(&:directory?)
      .reject { |path| path.basename.to_s.start_with?(".") }
    unless registry.empty?
      dirs = dirs.select { |path| registry.key?(path.basename.to_s) }
    end
    dirs.sort { |left, right| compare_paths(left.to_s, right.to_s) }
  end

  def package_files(package_dir)
    Dir.glob(package_dir.join("**", "*").to_s)
      .map { |path| Pathname(path) }
      .select(&:file?)
  end

  def linkable_files(files)
    sorted_unique(
      files.select { |path| LINKABLE_EXTENSIONS.include?(path.extname.downcase) }
    )
  end

  def relative_path(path, root = packages_dir)
    path.relative_path_from(root).to_s
  end

  def html(value)
    CGI.escapeHTML(value.to_s)
  end

  def url_path(value)
    value
      .gsub("%", "%25")
      .gsub(" ", "%20")
      .gsub("#", "%23")
      .gsub("?", "%3F")
      .gsub('"', "%22")
      .gsub("'", "%27")
      .gsub("<", "%3C")
      .gsub(">", "%3E")
  end

  def release_versions(package_dir, package_name)
    reg_entry = registry[package_name]
    if reg_entry.is_a?(Hash) && !reg_entry.empty?
      return reg_entry.keys.sort { |a, b| compare_paths(b, a) }.map do |ver|
        info = reg_entry[ver] || {}
        release_rel = "#{package_name}/#{ver}/#{package_name}-#{ver}.release.json"
        archive_rel = "#{package_name}/#{ver}/#{package_name}-#{ver}.zip"
        {
          version: ver,
          release_rel: packages_dir.join(release_rel).file? ? release_rel : nil,
          archive_rel: packages_dir.join(archive_rel).file? ? archive_rel : nil,
          sha256: info["archive_sha256"].to_s
        }
      end
    end

    package_dir.children.select(&:directory?).sort { |a, b| compare_paths(b.basename.to_s, a.basename.to_s) }.map do |vdir|
      ver = vdir.basename.to_s
      release_rel = "#{package_name}/#{ver}/#{package_name}-#{ver}.release.json"
      archive_rel = "#{package_name}/#{ver}/#{package_name}-#{ver}.zip"
      {
        version: ver,
        release_rel: packages_dir.join(release_rel).file? ? release_rel : nil,
        archive_rel: packages_dir.join(archive_rel).file? ? archive_rel : nil,
        sha256: ""
      }
    end
  end

  def package_card(package_dir)
    files = package_files(package_dir)
    linkable = linkable_files(files)
    package_name = package_dir.basename.to_s
    versions = release_versions(package_dir, package_name)
    latest = versions.first

    lines = [
      %(    <article class="package" data-pkg="#{html(package_name)}">),
      '      <div class="pkg-head">',
      %(        <h2><code>#{html(package_name)}</code></h2>)
    ]
    if latest
      lines << %(        <span class="ver-pill">v#{html(latest[:version])} &middot; Apache-2.0</span>)
    end
    lines << "      </div>"
    lines << %(      <p class="pkg-cmd"><code>jayotee pkg add #{html(package_name)}</code></p>)

    if latest
      links = []
      if latest[:release_rel]
        links << %(<a href="#{html(url_path(latest[:release_rel]))}">Release manifest</a>)
      end
      if latest[:archive_rel]
        links << %(<a href="#{html(url_path(latest[:archive_rel]))}">Bundle (.zip)</a>)
      end
      unless links.empty?
        lines << %(      <div class="pkg-links">#{links.join(' <span aria-hidden="true">&middot;</span> ')}</div>)
      end
      unless latest[:sha256].empty?
        lines << %(      <p class="pkg-sha">sha256: <code>#{html(latest[:sha256][0, 16])}&hellip;</code></p>)
      end
    end

    unless linkable.empty?
      lines << '      <ul class="pkg-docs">'
      linkable.each do |path|
        href = url_path(relative_path(path))
        label = relative_path(path, package_dir)
        lines << %(        <li><a href="#{html(href)}">#{html(label)}</a></li>)
      end
      lines << "      </ul>"
    end

    lines << "    </article>"
    lines.join("\n")
  end

  def render_page
    dirs = package_directories
    cards =
      if dirs.empty?
        ['    <p class="empty">No packages found.</p>']
      else
        dirs.map { |package_dir| package_card(package_dir) }
      end

    count = dirs.length

    lines = [
      "<!doctype html>",
      '<html lang="en">',
      "<head>",
      '  <meta charset="utf-8">',
      '  <meta name="viewport" content="width=device-width, initial-scale=1">',
      "  <title>JAyoTee Packages</title>",
      %(  <meta name="description" content="Official JAyoTee package registry index: #{count} versioned Apache-2.0 jyt_* bundles with release manifests and SHA-256 verification.">),
      '  <link rel="icon" href="../assets/jayotee/icon/favicon.ico">',
      '  <link rel="apple-touch-icon" href="../assets/jayotee/icon/apple-touch-icon.png">',
      '  <meta property="og:title" content="JAyoTee Packages">',
      '  <meta property="og:description" content="Official JAyoTee package registry index with versioned jyt_* bundles and SHA-256 release manifests.">',
      '  <meta property="og:image" content="https://www.jayteesf.com/assets/jayotee/social/jayotee-1200x630.png">',
      "  <style>",
      "    * { box-sizing: border-box; }",
      "    :root {",
      "      color-scheme: light dark;",
      "      --bg: #fffaf1;",
      "      --panel: #fffdf8;",
      "      --soft: #fff0d4;",
      "      --night: #291135;",
      "      --ink: #291135;",
      "      --muted: #694d73;",
      "      --line: #d7cbd7;",
      "      --link: #662879;",
      "      --mint: #83e8d5;",
      "      --honey: #ffb73f;",
      '      --display: "Avenir Next", "Helvetica Neue", -apple-system, BlinkMacSystemFont, sans-serif;',
      '      --editorial: Georgia, "Times New Roman", serif;',
      '      --mono: "SFMono-Regular", Menlo, Consolas, monospace;',
      "    }",
      "    @media (prefers-color-scheme: dark) {",
      '      :root:not([data-theme="light"]) {',
      "        --bg: #1f0d2a;",
      "        --panel: #291135;",
      "        --soft: #341744;",
      "        --ink: #fff0d4;",
      "        --muted: #d6c3de;",
      "        --line: #543764;",
      "        --link: #83e8d5;",
      "      }",
      "    }",
      '    :root[data-theme="dark"] {',
      "      --bg: #1f0d2a;",
      "      --panel: #291135;",
      "      --soft: #341744;",
      "      --ink: #fff0d4;",
      "      --muted: #d6c3de;",
      "      --line: #543764;",
      "      --link: #83e8d5;",
      "    }",
      "    body {",
      "      margin: 0;",
      "      background: var(--bg);",
      "      color: var(--ink);",
      '      font: 17px/1.55 -apple-system, BlinkMacSystemFont, "Helvetica Neue", sans-serif;',
      "      -webkit-font-smoothing: antialiased;",
      "    }",
      "    a { color: var(--link); text-underline-offset: 0.2em; }",
      "    a:hover { text-decoration-thickness: 2px; }",
      "    a:focus-visible, input:focus-visible, button:focus-visible { outline: 3px solid currentColor; outline-offset: 4px; }",
      "    .wrap { max-width: 1120px; margin: 0 auto; padding-inline: clamp(16px, 4vw, 32px); }",
      "    .masthead {",
      "      background: var(--night);",
      "      color: #fff0d4;",
      "      border-bottom: 1px solid #462658;",
      "      padding: 1.2rem 0 clamp(2rem, 4.5vw, 3.2rem);",
      "    }",
      "    .top-nav {",
      "      display: flex;",
      "      flex-wrap: wrap;",
      "      align-items: center;",
      "      justify-content: space-between;",
      "      gap: 0.75rem 1.5rem;",
      "      padding-bottom: 1.25rem;",
      "      margin-bottom: 1.5rem;",
      "      border-bottom: 1px solid rgba(255, 240, 212, 0.16);",
      "    }",
      "    .top-nav .brand-link { display: inline-flex; align-items: center; min-height: 44px; text-decoration: none; }",
      "    .top-nav .brand-link img { display: block; height: 34px; width: auto; }",
      "    .top-nav .nav-links { display: flex; flex-wrap: wrap; align-items: center; gap: 0.5rem 1.25rem; }",
      "    .top-nav .nav-links a {",
      "      display: inline-flex; align-items: center; min-height: 44px;",
      "      color: #fff0d4; text-decoration: none; font: 600 0.94rem/1.3 var(--display);",
      "    }",
      "    .top-nav .nav-links a:hover { color: var(--mint); text-decoration: underline; }",
      "    .eyebrow {",
      "      margin: 0 0 0.45rem;",
      "      font: 600 0.78rem/1.5 var(--mono);",
      "      text-transform: uppercase;",
      "      letter-spacing: 0.13em;",
      "      color: var(--mint);",
      "    }",
      "    h1 {",
      "      margin: 0 0 0.55rem;",
      "      font: 700 clamp(2.1rem, 4.8vw, 3.4rem)/1.05 var(--display);",
      "      letter-spacing: -0.044em;",
      "      color: #fff0d4;",
      "    }",
      "    .lead {",
      "      margin: 0 0 1.2rem;",
      "      font: clamp(1.05rem, 1.5vw, 1.25rem)/1.5 var(--editorial);",
      "      max-width: 58ch;",
      "      color: #fff0d4;",
      "    }",
      "    .hero-meta {",
      "      display: flex;",
      "      flex-wrap: wrap;",
      "      align-items: center;",
      "      gap: 0.7rem 1.25rem;",
      "      font: 500 0.88rem/1.5 var(--mono);",
      "      color: #d6c3de;",
      "    }",
      "    .hero-meta a { color: var(--mint); font-weight: 600; }",
      "    .hero-meta strong { color: var(--honey); }",
      "    main { padding-block: 2rem 3.5rem; }",
      "    .toolbar {",
      "      display: flex;",
      "      flex-wrap: wrap;",
      "      align-items: center;",
      "      justify-content: space-between;",
      "      gap: 0.85rem 1.25rem;",
      "      margin-bottom: 1.5rem;",
      "      padding: 0.9rem 1.1rem;",
      "      background: var(--soft);",
      "      border: 1px solid var(--line);",
      "      border-radius: 10px;",
      "    }",
      "    .search-box { display: flex; align-items: center; gap: 0.6rem; flex: 1; min-width: min(280px, 100%); }",
      "    .search-box label { font: 600 0.85rem/1.3 var(--mono); text-transform: uppercase; letter-spacing: 0.06em; color: var(--muted); white-space: nowrap; }",
      "    .search-box input {",
      "      width: 100%;",
      "      min-height: 40px;",
      "      padding: 0.45rem 0.75rem;",
      "      border: 1px solid var(--line);",
      "      border-radius: 6px;",
      "      background: var(--panel);",
      "      color: var(--ink);",
      "      font: inherit;",
      "    }",
      "    .filter-status { margin: 0; font: 500 0.88rem/1.4 var(--mono); color: var(--muted); }",
      "    .pkg-grid {",
      "      display: grid;",
      "      grid-template-columns: repeat(auto-fill, minmax(min(300px, 100%), 1fr));",
      "      gap: 1rem;",
      "    }",
      "    .package {",
      "      background: var(--panel);",
      "      border: 1px solid var(--line);",
      "      border-top: 3px solid var(--link);",
      "      border-radius: 10px;",
      "      padding: 1rem 1.15rem;",
      "      display: flex;",
      "      flex-direction: column;",
      "      gap: 0.55rem;",
      "    }",
      "    .pkg-head { display: flex; align-items: baseline; justify-content: space-between; gap: 0.5rem; }",
      "    .package h2 { margin: 0; font: 700 1.12rem/1.25 var(--display); letter-spacing: -0.02em; }",
      "    .package h2 code { font-family: var(--mono); font-size: 0.96em; color: var(--ink); }",
      "    .ver-pill {",
      "      display: inline-block;",
      "      padding: 0.14rem 0.5rem;",
      "      border-radius: 999px;",
      "      background: var(--soft);",
      "      border: 1px solid var(--line);",
      "      font: 600 0.76rem/1.4 var(--mono);",
      "      color: var(--muted);",
      "      white-space: nowrap;",
      "    }",
      "    .pkg-cmd {",
      "      margin: 0;",
      "      padding: 0.45rem 0.65rem;",
      "      border-radius: 6px;",
      "      background: #291135;",
      "      color: #fff0d4;",
      "      font: 500 0.83rem/1.4 var(--mono);",
      "      overflow-x: auto;",
      "    }",
      "    @media (prefers-color-scheme: dark) {",
      '      :root:not([data-theme="light"]) .pkg-cmd { background: #15081d; border: 1px solid #543764; }',
      "    }",
      "    .pkg-links { display: flex; flex-wrap: wrap; align-items: center; gap: 0.35rem 0.6rem; font: 600 0.88rem/1.4 var(--display); }",
      "    .pkg-links a { display: inline-flex; align-items: center; min-height: 36px; }",
      "    .pkg-sha { margin: 0; font: 500 0.78rem/1.4 var(--mono); color: var(--muted); }",
      "    .pkg-docs { margin: 0.25rem 0 0; padding-left: 1.15rem; font-size: 0.9rem; }",
      "    footer {",
      "      border-top: 1px solid var(--line);",
      "      padding: 1.5rem 0 2.5rem;",
      "      color: var(--muted);",
      "      font-size: 0.88rem;",
      "    }",
      "    .footer-inner { display: flex; flex-wrap: wrap; justify-content: space-between; gap: 0.5rem 1.5rem; }",
      "    footer p { margin: 0; }",
      "    [hidden] { display: none !important; }",
      "  </style>",
      "</head>",
      "<body>",
      '  <header class="masthead">',
      '    <div class="wrap">',
      '      <nav class="top-nav" aria-label="JAyoTee navigation">',
      '        <a class="brand-link" href="../articles/jayotee-docs-index.html" aria-label="JAyoTee documentation home">',
      '          <img src="../assets/jayotee/wordmark/jayotee-lockup-dark.svg" alt="JAyoTee" height="34">',
      "        </a>",
      '        <div class="nav-links">',
      '          <a href="../articles/jayotee-docs-index.html">Docs</a>',
      '          <a href="../jayotee/kit/index.html">Brand kit</a>',
      '          <a href="../jayotee-bench-scorecard.html">Benchmarks</a>',
      '          <a href="../index.html">JayTeeSF</a>',
      "        </div>",
      "      </nav>",
      '      <p class="eyebrow">Package registry &nbsp;/&nbsp; JAyoTee</p>',
      "      <h1>JAyoTee Packages</h1>",
      '      <p class="lead">Versioned <code>jyt_*</code> packages for web servers, databases, native GUIs, mobile &amp; TV targets, compression, and tooling — each verified by SHA-256 manifest.</p>',
      '      <div class="hero-meta">',
      %(        <span><strong>#{count}</strong> packages</span>),
      '        <span aria-hidden="true">&middot;</span>',
      '        <span>Apache-2.0</span>',
      '        <span aria-hidden="true">&middot;</span>',
      '        <a href="registry-v1.json">registry-v1.json</a>',
      '        <span aria-hidden="true">&middot;</span>',
      '        <a href="../articles/jayotee-guide-packages-3.html">Guide 3: Using packages</a>',
      "      </div>",
      "    </div>",
      "  </header>",
      "",
      '  <main class="wrap">',
      '    <div class="toolbar">',
      '      <div class="search-box">',
      '        <label for="pkg-filter">Filter</label>',
      '        <input id="pkg-filter" type="search" placeholder="Search jyt_web, jyt_sqlite3, jyt_ios…" autocomplete="off">',
      "      </div>",
      %(      <p class="filter-status" id="pkg-status" role="status" aria-live="polite">Showing #{count} of #{count} packages</p>),
      "    </div>",
      "",
      '    <div class="pkg-grid" id="pkg-grid">',
      *cards,
      "    </div>",
      "  </main>",
      "",
      "  <footer>",
      '    <div class="wrap footer-inner">',
      %(      <p class="generated-at">Registry index generated #{html(generated_at)}</p>),
      '      <p class="generated-at">&copy; 2014&ndash;2027 JayTeeSF. All rights reserved.</p>',
      "    </div>",
      "  </footer>",
      "  <script>",
      "    (() => {",
      '      const input = document.getElementById("pkg-filter");',
      '      const status = document.getElementById("pkg-status");',
      '      const cards = [...document.querySelectorAll("[data-pkg]")];',
      "      if (!input || !status) return;",
      "      input.addEventListener(\"input\", () => {",
      "        const q = input.value.trim().toLowerCase();",
      "        let visible = 0;",
      "        for (const card of cards) {",
      '          const hit = !q || card.dataset.pkg.toLowerCase().includes(q);',
      "          card.hidden = !hit;",
      "          if (hit) visible++;",
      "        }",
      '        status.textContent = `Showing ${visible} of ${cards.length} packages`;',
      "      });",
      "    })();",
      "  </script>",
      "</body>",
      "</html>",
      ""
    ]

    lines.join("\n")
  end
end

packages_dir = ARGV.fetch(0, File.join(__dir__, "packages"))
generated_at = ENV.fetch("PACKAGES_INDEX_GENERATED_AT") { Time.now.utc.iso8601 }

PackagesIndex.new(
  packages_dir,
  generated_at: generated_at
).generate
