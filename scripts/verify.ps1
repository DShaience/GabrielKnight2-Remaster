<#
.SYNOPSIS
  Checks the GK2 HD remaster files.

.EXAMPLE
  .\verify.ps1 -GameDir "C:\Games\GK2" -HdDir "C:\Games\GK2\MOVIES_HD"
  Checks that every game movie has an HD file, and the HD files against MOVIES_HD\SHA256SUMS.txt.

.EXAMPLE
  .\verify.ps1 -Download "$HOME\Downloads\ScummVM-GK2-HD-0.1.0-win64.zip"
  Checks a download against the SHA-256 in manifest.json.
#>
param(
	[string]$GameDir,
	[string]$HdDir,
	[string[]]$Download,
	[switch]$SkipHashes
)
$ErrorActionPreference = 'Stop'
$manifest = Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot '..\manifest.json') | ConvertFrom-Json
$failed = $false

foreach ($file in $Download) {
	$name = Split-Path -Leaf $file
	$expected = @($manifest.downloads.scummvm_windows) + @($manifest.downloads.video_pack.parts) |
		Where-Object { $_ -and $_.file -eq $name } | Select-Object -First 1
	if (-not $expected -or -not $expected.sha256) {
		Write-Host "?    $name is not in manifest.json (or has no checksum yet)"; $failed = $true; continue
	}
	$actual = (Get-FileHash -Algorithm SHA256 -LiteralPath $file).Hash.ToLower()
	if ($actual -eq $expected.sha256.ToLower()) { Write-Host "OK   $name" }
	else { Write-Host "BAD  $name (checksum differs: download it again)"; $failed = $true }
}

if ($GameDir -or $HdDir) {
	if (-not $GameDir -and $HdDir) { $GameDir = Split-Path -Parent $HdDir }
	if (-not $HdDir) { $HdDir = Join-Path $GameDir 'MOVIES_HD' }
	$movieDir = Join-Path $GameDir $manifest.game.movie_dir
	if (-not (Test-Path -LiteralPath $movieDir)) { throw "No $($manifest.game.movie_dir) folder in $GameDir" }
	if (-not (Test-Path -LiteralPath $HdDir)) { throw "HD folder not found: $HdDir" }

	$movies = Get-ChildItem -LiteralPath $movieDir -Filter "*$($manifest.game.movie_ext)" | ForEach-Object { $_.BaseName }
	$exts = $manifest.hd_video.extensions
	$missing = $movies | Where-Object { $m = $_; -not ($exts | Where-Object { Test-Path -LiteralPath (Join-Path $HdDir "$m$_") }) }
	Write-Host "$($movies.Count) game movies, $($movies.Count - @($missing).Count) with an HD file"
	if ($missing) {
		Write-Host "Missing HD files (these play in the original resolution): $($missing -join ', ')"
		$failed = $true
	}

	$sums = 'SHA256SUMS.txt', 'SHA256SUMS' | ForEach-Object { Join-Path $HdDir $_ } |
		Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
	if (-not $SkipHashes -and -not $sums) {
		Write-Host "No SHA256SUMS.txt in $HdDir`: the HD files were not checked (unzip the whole pack again)"
		$failed = $true
	}
	if (-not $SkipHashes -and $sums) {
		Write-Host "Checking the HD files against $(Split-Path -Leaf $sums) (a few minutes)..."
		$bad = 0; $n = 0
		foreach ($line in Get-Content -LiteralPath $sums) {
			if ($line -notmatch '^([0-9a-fA-F]{64}) [ *](.+)$') { continue }
			$path = Join-Path $HdDir $Matches[2]; $n++
			if (-not (Test-Path -LiteralPath $path)) { continue }
			if ((Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash -ne $Matches[1].ToUpper()) {
				Write-Host "BAD  $($Matches[2])"; $bad++
			}
		}
		Write-Host "Checksums: $($n - $bad) of $n match"
		if ($bad) { $failed = $true }
	}
}

if (-not ($Download -or $GameDir -or $HdDir)) { Get-Help $MyInvocation.MyCommand.Path; exit 2 }
if ($failed) { exit 1 } else { Write-Host 'All good.' }
