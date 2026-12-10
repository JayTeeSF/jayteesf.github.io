#Requires -Version 5.1
<#
.SYNOPSIS
  Hey Programming Language one-line installer for native Windows (PowerShell 5.1+ / 7+).
.DESCRIPTION
  Downloads hey-<Version>-windows-x64.zip and SHA256SUMS (or reads from -FromDir),
  verifies SHA-256 before extraction, installs atomically under %LOCALAPPDATA%\Hey,
  updates User PATH idempotently, and runs `hey.exe doctor`.
  Zero WSL, zero MSYS2, zero MSVC/Visual Studio required.
.EXAMPLE
  irm https://jayteesf.com/install.ps1 | iex
.EXAMPLE
  .\install.ps1 -Version 0.99.619a -Prefix "$env:LOCALAPPDATA\Hey" -Targets "linux-x64,darwin-arm64"
#>
[CmdletBinding()]
param(
  [string]$Version = "0.99.619a",
  [string]$Prefix = "",
  [string]$FromDir = "",
  [string]$BaseUrl = "https://github.com/JayTeeSF/hey/releases/download",
  [string]$Targets = "",
  [switch]$NoModifyPath
)

$ErrorActionPreference = "Stop"

function Write-HeyLog {
  param([string]$Message)
  Write-Host "hey-install: $Message"
}

function Fail-HeyInstall {
  param([string]$Message)
  Write-Error "hey-install: error: $Message"
  exit 1
}

function Get-ExpectedSha256 {
  param(
    [string]$SumsPath,
    [string]$ArtifactName
  )
  foreach ($rawLine in (Get-Content -Path $SumsPath -Encoding UTF8)) {
    $line = $rawLine.Trim()
    if ($line.Length -lt 66) { continue }
    $parts = $line -split '\s+', 2
    if ($parts.Count -lt 2) { continue }
    $hash = $parts[0].Trim().ToLowerInvariant()
    $name = $parts[1].Trim().TrimStart('*')
    if ($name.StartsWith('./')) { $name = $name.Substring(2) }
    if ($name -eq $ArtifactName) {
      return $hash
    }
  }
  return ""
}

function Update-UserPathIdempotent {
  param([string]$BinDir)
  $currentPath = [Environment]::GetEnvironmentVariable("Path", "User")
  if ([string]::IsNullOrEmpty($currentPath)) {
    $currentPath = ""
  }
  $segments = @($currentPath -split ';' | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
  $normalizedTarget = $BinDir.TrimEnd('\').ToLowerInvariant()
  foreach ($seg in $segments) {
    if ($seg.TrimEnd('\').ToLowerInvariant() -eq $normalizedTarget) {
      Write-HeyLog "User PATH already contains $BinDir"
      return
    }
  }
  $newPath = if ($segments.Count -gt 0) { "$BinDir;$($segments -join ';')" } else { $BinDir }
  [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
  if ($env:PATH -notlike "*$BinDir*") {
    $env:PATH = "$BinDir;$env:PATH"
  }
  Write-HeyLog "added $BinDir to User PATH"
}

function Install-HeyWindows {
  if ([string]::IsNullOrWhiteSpace($Prefix)) {
    $baseLocal = if (-not [string]::IsNullOrWhiteSpace($env:LOCALAPPDATA)) { $env:LOCALAPPDATA } else { Join-Path $HOME "AppData\Local" }
    $Prefix = Join-Path $baseLocal "Hey"
  }

  $target = "windows-x64"
  $archiveName = "hey-$Version-$target.zip"

  # Ensure TLS 1.2+ on Windows PowerShell 5.1
  try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  } catch {
    # PowerShell 7+ handles TLS negotiation natively
  }

  $tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("hey-install-" + [Guid]::NewGuid().ToString("N"))
  New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null

  try {
    $archivePath = Join-Path $tempRoot $archiveName
    $sumsPath = Join-Path $tempRoot "SHA256SUMS"

    Write-HeyLog "installing Hey v$Version ($target) into $Prefix"

    if (-not [string]::IsNullOrWhiteSpace($FromDir)) {
      if (-not (Test-Path -Path $FromDir -PathType Container)) {
        Fail-HeyInstall "-FromDir does not exist: $FromDir"
      }
      $localArchive = Join-Path $FromDir $archiveName
      $localSums = Join-Path $FromDir "SHA256SUMS"
      if (-not (Test-Path -Path $localArchive -PathType Leaf)) {
        Fail-HeyInstall "archive not found in -FromDir: $localArchive"
      }
      if (-not (Test-Path -Path $localSums -PathType Leaf)) {
        Fail-HeyInstall "SHA256SUMS not found in -FromDir: $localSums"
      }
      Copy-Item -Path $localArchive -Destination $archivePath -Force
      Copy-Item -Path $localSums -Destination $sumsPath -Force
    } else {
      $releaseUrl = "$BaseUrl/v$Version"
      Write-HeyLog "downloading $releaseUrl/$archiveName"
      Invoke-WebRequest -Uri "$releaseUrl/$archiveName" -OutFile $archivePath -UseBasicParsing
      Invoke-WebRequest -Uri "$releaseUrl/SHA256SUMS" -OutFile $sumsPath -UseBasicParsing
    }

    $expectedSha = Get-ExpectedSha256 -SumsPath $sumsPath -ArtifactName $archiveName
    if ([string]::IsNullOrWhiteSpace($expectedSha)) {
      Fail-HeyInstall "SHA256SUMS does not contain an entry for $archiveName"
    }

    $actualSha = (Get-FileHash -Path $archivePath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actualSha -ne $expectedSha) {
      Fail-HeyInstall "SHA-256 checksum mismatch for $archiveName (expected $expectedSha, got $actualSha)"
    }
    Write-HeyLog "verified SHA-256 ($actualSha)"

    $toolchainsDir = Join-Path $Prefix "toolchains"
    $binDir = Join-Path $Prefix "bin"
    New-Item -ItemType Directory -Path $toolchainsDir -Force | Out-Null
    New-Item -ItemType Directory -Path $binDir -Force | Out-Null

    $stageDir = Join-Path $toolchainsDir (".stage-" + [Guid]::NewGuid().ToString("N"))
    Expand-Archive -Path $archivePath -DestinationPath $stageDir -Force

    $extractedRoot = Join-Path $stageDir "hey-$Version-$target"
    if (-not (Test-Path -Path $extractedRoot -PathType Container)) {
      if (Test-Path -Path (Join-Path $stageDir "bin\hey.exe") -PathType Leaf) {
        $extractedRoot = $stageDir
      } else {
        Fail-HeyInstall "unexpected archive layout: missing hey-$Version-$target\bin\hey.exe"
      }
    }

    $installDir = Join-Path $toolchainsDir $Version
    if (Test-Path -Path $installDir) {
      Remove-Item -Path $installDir -Recurse -Force
    }
    Move-Item -Path $extractedRoot -Destination $installDir
    if (Test-Path -Path $stageDir) {
      Remove-Item -Path $stageDir -Recurse -Force
    }

    $installBin = Join-Path $installDir "bin"
    foreach ($tool in @("hey.exe", "hey-compile.exe", "hey-package.exe", "hey-packager.exe", "hey-install.exe")) {
      $srcTool = Join-Path $installBin $tool
      if (Test-Path -Path $srcTool -PathType Leaf) {
        $cmdName = [System.IO.Path]::GetFileNameWithoutExtension($tool) + ".cmd"
        $shimPath = Join-Path $binDir $cmdName
        $shimBody = "@echo off`r`n`"$srcTool`" %*`r`n"
        Set-Content -Path $shimPath -Value $shimBody -Encoding ASCII
      }
    }

    $heyExe = Join-Path $installBin "hey.exe"

    if (-not [string]::IsNullOrWhiteSpace($Targets)) {
      foreach ($rawTarget in ($Targets -split ',')) {
        $extra = $rawTarget.Trim()
        if ([string]::IsNullOrWhiteSpace($extra)) { continue }
        $localPack = if (-not [string]::IsNullOrWhiteSpace($FromDir)) { Join-Path $FromDir "hey-target-$Version-$extra.tar.gz" } else { "" }
        if ((-not [string]::IsNullOrWhiteSpace($localPack)) -and (Test-Path -Path $localPack -PathType Leaf)) {
          & $heyExe target add $extra --from-archive $localPack
        } else {
          & $heyExe target add $extra
        }
        if ($LASTEXITCODE -ne 0) {
          Fail-HeyInstall "failed installing cross target $extra"
        }
      }
    }

    if (-not $NoModifyPath) {
      Update-UserPathIdempotent -BinDir $installBin
      Update-UserPathIdempotent -BinDir $binDir
    }

    Write-HeyLog "running hey.exe doctor"
    & $heyExe doctor
    if ($LASTEXITCODE -ne 0) {
      Fail-HeyInstall "hey.exe doctor reported an error (exit $LASTEXITCODE)"
    }

    Write-HeyLog "installation complete: $heyExe"
  } finally {
    if (Test-Path -Path $tempRoot) {
      Remove-Item -Path $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
  }
}

Install-HeyWindows
