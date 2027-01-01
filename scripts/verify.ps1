<#
.SYNOPSIS
  Checks the GK2 HD remaster files.

.DESCRIPTION
  Works on its own (https://downloads.gk2remastered.org/verify.ps1) or from the repo (scripts\verify.ps1, which also
  reads ..\manifest.json). Run it from PowerShell:
    powershell -ExecutionPolicy Bypass -File .\verify.ps1 -GameDir "C:\...\GK2"

.EXAMPLE
  .\verify.ps1 -GameDir "C:\Games\GK2" -HdDir "C:\Games\GK2\MOVIES_HD"
  Checks that every game movie has an HD file, and the HD files against MOVIES_HD\SHA256SUMS.txt.

.EXAMPLE
  .\verify.ps1 -Download "$HOME\Downloads\ScummVM-GK2-HD-0.1.0-win64.zip"
  Checks a download against its SHA-256: from manifest.json, or from the .sha256 file downloaded next to it.
  Several files: separate them with commas, in one pair of quotes.
#>
param(
	[string]$GameDir,
	[string]$HdDir,
	[string[]]$Download,
	[switch]$SkipHashes
)
$ErrorActionPreference = 'Stop'
$mf = Join-Path $PSScriptRoot '..\manifest.json'
$manifest = if (Test-Path -LiteralPath $mf) { Get-Content -Raw -LiteralPath $mf | ConvertFrom-Json } else {
	# on its own, without the repo: the same facts as manifest.json
	[pscustomobject]@{ game = [pscustomobject]@{ movie_dir = 'MOVIES'; movie_ext = '.VMD' }; hd_video = [pscustomobject]@{ extensions = @('.mp4') }
		downloads = [pscustomobject]@{ scummvm_windows = $null; video_pack = [pscustomobject]@{ parts = @() } } }
}
$failed = $false

foreach ($file in @($Download | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })) {
	$name = Split-Path -Leaf $file
	if (-not (Test-Path -LiteralPath $file)) { Write-Host "?    $file`: file not found"; $failed = $true; continue }
	$expected = @($manifest.downloads.scummvm_windows) + @($manifest.downloads.video_pack.parts) |
		Where-Object { $_ -and $_.file -eq $name } | Select-Object -First 1
	$want = if ($expected -and $expected.sha256) { $expected.sha256 }
		elseif (Test-Path -LiteralPath "$file.sha256") { ((Get-Content -Raw -LiteralPath "$file.sha256") -split '\s+')[0] }
	if (-not $want) {
		Write-Host "?    $name`: no checksum (put its .sha256 from the download page next to it)"; $failed = $true; continue
	}
	$actual = (Get-FileHash -Algorithm SHA256 -LiteralPath $file).Hash.ToLower()
	if ($actual -eq $want.ToLower()) { Write-Host "OK   $name" }
	else { Write-Host "BAD  $name (checksum differs: download it again)"; $failed = $true }
}

if ($GameDir -or $HdDir) {
	if (-not $GameDir -and $HdDir) { $GameDir = Split-Path -Parent $HdDir }
	if (-not $HdDir) { $HdDir = Join-Path $GameDir 'MOVIES_HD' }
	$movieDir = Join-Path $GameDir $manifest.game.movie_dir
	if (-not (Test-Path -LiteralPath $movieDir)) {
		Write-Host "No $($manifest.game.movie_dir) folder in $GameDir`: -GameDir must be the game folder (the one with RESSCI.000)"; exit 1 }
	if (-not (Test-Path -LiteralPath $HdDir)) { Write-Host "No HD folder at $HdDir (put MOVIES_HD there, or give -HdDir)"; exit 1 }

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
		$bad = 0; $n = 0; $miss = 0
		foreach ($line in Get-Content -LiteralPath $sums) {
			if ($line -notmatch '^([0-9a-fA-F]{64}) [ *](.+)$') { continue }
			$path = Join-Path $HdDir $Matches[2]; $n++
			if (-not (Test-Path -LiteralPath $path)) { $miss++; continue }
			if ((Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash -ne $Matches[1].ToUpper()) {
				Write-Host "BAD  $($Matches[2])"; $bad++
			}
		}
		Write-Host "Checksums: $($n - $bad - $miss) of $n match$(if ($miss) { " ($miss missing)" })"
		if ($bad) { $failed = $true }
	}
}

if (-not ($Download -or $GameDir -or $HdDir)) { Get-Help $MyInvocation.MyCommand.Path; exit 2 }
if ($failed) { exit 1 } else { Write-Host 'All good.' }
