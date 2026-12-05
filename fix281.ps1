$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

Write-Host "=== CONG CU CAP NHAT NHANH LUAVIETSUP (CUU HO BAN 2.8.1 -> MOI NHAT) ===" -ForegroundColor Cyan

$candidates = @()
if ($env:LUAVIETSUP_DIR) { $candidates += $env:LUAVIETSUP_DIR }
if ($PSScriptRoot) { $candidates += $PSScriptRoot }
$candidates += (Get-Location).Path
if ($env:LOCALAPPDATA) { $candidates += (Join-Path $env:LOCALAPPDATA 'Programs\luaVietsup') }
if ($env:ProgramFiles) { $candidates += (Join-Path $env:ProgramFiles 'luaVietsup') }

try {
    $wsh = New-Object -ComObject WScript.Shell
    foreach ($desk in @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('CommonDesktopDirectory'))) {
        if ($desk) {
            $lnk = Join-Path $desk 'luaVietsup.lnk'
            if (Test-Path -LiteralPath $lnk) {
                $target = $wsh.CreateShortcut($lnk).TargetPath
                if ($target -and [IO.Path]::IsPathRooted($target)) {
                    $candidates += [IO.Path]::GetDirectoryName($target)
                }
            }
        }
    }
} catch {}

$appDir = $null
foreach ($cand in $candidates) {
    if (-not $cand) { continue }
    try {
        $full = [IO.Path]::GetFullPath($cand)
        if ((Test-Path -LiteralPath (Join-Path $full 'main.py') -PathType Leaf) -and
            ((Test-Path -LiteralPath (Join-Path $full '_internal') -PathType Container) -or
             (Test-Path -LiteralPath (Join-Path $full 'app\common\updater_runtime.py') -PathType Leaf))) {
            $appDir = $full
            break
        }
    } catch {}
}

if (-not $appDir) {
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = 'Chon thu muc cai dat luaVietsup (noi chua luaVietsup.exe va main.py)'
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $appDir = [IO.Path]::GetFullPath($dlg.SelectedPath)
    }
}

if (-not $appDir -or -not (Test-Path -LiteralPath (Join-Path $appDir 'main.py') -PathType Leaf)) {
    throw "Khong tim thay thu muc cai dat luaVietsup hop le!"
}

Write-Host "[1/4] Thu muc luaVietsup: $appDir" -ForegroundColor Green

# Chi dong cac tien trinh co duong dan tuyet doi nam ben trong $appDir (TUYET DOI khong dong Registry/System)
$appPrefix = $appDir.TrimEnd('\') + '\'
$procs = Get-CimInstance Win32_Process | Where-Object {
    $_.ProcessId -gt 4 -and $_.ProcessId -ne $PID -and $_.ExecutablePath -and
    [IO.Path]::IsPathRooted($_.ExecutablePath) -and
    $_.ExecutablePath.StartsWith($appPrefix, [System.StringComparison]::OrdinalIgnoreCase)
}
foreach ($p in $procs) {
    Write-Host "      Dang dong tien trinh ung dung: $($p.Name) (PID $($p.ProcessId))"
    try { Stop-Process -Id $p.ProcessId -Force -ErrorAction Stop } catch {}
}
if ($procs) { Start-Sleep -Milliseconds 800 }

$manifestUrl = 'https://raw.githubusercontent.com/Hoatokisaki/vietsub/main/version.json'
Write-Host "[2/4] Dang kiem tra ban cap nhat moi nhat..." -ForegroundColor Cyan
$manifest = Invoke-RestMethod -Uri ($manifestUrl + '?t=' + [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()) -Method Get
$ver = [string]$manifest.version
$dlUrl = [string]$manifest.download_url
$expectedSha = ([string]$manifest.sha256).Trim().ToLowerInvariant()

$tmpDir = Join-Path ([IO.Path]::GetTempPath()) ("lvs_fix281_" + [Guid]::NewGuid().ToString('N').Substring(0, 8))
[IO.Directory]::CreateDirectory($tmpDir) | Out-Null
$zipFile = Join-Path $tmpDir "luaVietsup_Patch_$ver.zip"

try {
    Write-Host "[3/4] Dang tai goi cap nhat v$ver ($($manifest.size_mb) MB)..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri $dlUrl -OutFile $zipFile -UseBasicParsing

    $actualSha = (Get-FileHash -LiteralPath $zipFile -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($expectedSha -and ($actualSha -ne $expectedSha)) {
        throw "Ma SHA-256 khong khop (nhan $actualSha, mong doi $expectedSha)!"
    }

    Write-Host "[4/4] Dang giai nen & ap dung ban v$ver..." -ForegroundColor Cyan
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [IO.Compression.ZipFile]::OpenRead($zipFile)
    try {
        foreach ($entry in $archive.Entries) {
            if ([string]::IsNullOrEmpty($entry.Name)) { continue }
            $rel = $entry.FullName.Replace('/', '\').TrimStart('\')
            if ($rel.Contains('..')) { continue }
            $dst = Join-Path $appDir $rel
            [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dst)) | Out-Null
            [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $dst, $true)
        }
    } finally {
        $archive.Dispose()
    }

    $utf8NoBom = [Text.UTF8Encoding]::new($false)
    foreach ($vRel in @('installed_version.txt', 'source\patches\installed_version.txt')) {
        $vp = Join-Path $appDir $vRel
        if (($vRel -eq 'installed_version.txt') -or (Test-Path -LiteralPath ([IO.Path]::GetDirectoryName($vp)) -PathType Container)) {
            [IO.File]::WriteAllText($vp, "$ver`n", $utf8NoBom)
        }
    }

    Write-Host "[HOAN TAT] Da cap nhat thanh cong luaVietsup len v$ver!" -ForegroundColor Green
    if ($env:LUAVIETSUP_NO_LAUNCH -ne '1') {
        $exe = Join-Path $appDir 'luaVietsup.exe'
        if (Test-Path -LiteralPath $exe -PathType Leaf) {
            Start-Process -FilePath $exe -WorkingDirectory $appDir
        }
    }
} finally {
    Remove-Item -LiteralPath $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
}
