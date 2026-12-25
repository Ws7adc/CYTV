<#
.SYNOPSIS
    One-click CYTV installer for Windows.
.DESCRIPTION
    Downloads CYTV source, installs Node.js if needed, builds, creates
    desktop shortcut and starts the local service.
.EXAMPLE
    irm https://raw.githubusercontent.com/Ws7adc/CYTV/main/install.ps1 | iex
.EXAMPLE
    irm https://raw.githubusercontent.com/Ws7adc/CYTV/main/install.ps1 | iex -Password mypass -Port 8080
#>
param(
    [string]$Password = "123456",
    [int]$Port = 8080,
    [string]$InstallDir = (Join-Path $HOME "CYTV"),
    [switch]$NoShortcut,
    [switch]$NoLaunch
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$RepoZip = "https://codeload.github.com/Ws7adc/CYTV/zip/refs/heads/main"
$RepoUrl = "https://github.com/Ws7adc/CYTV"
$NodeVer = "v22.14.0"
$NodeZip = "https://npmmirror.com/mirrors/node/$NodeVer/node-$NodeVer-win-x64.zip"

function Write-Step($msg) { Write-Host "`n[CYTV] $msg" -ForegroundColor Cyan }

Write-Host @'
  ____ ___   ____ ______
 / ___/ _ \ / ___|_   _|
| |  | | | | |     | |
| |__| |_| | |___  | |
 \____\___/ \____| |_|
  Local video aggregator - one-click installer
'@ -ForegroundColor Blue

# 1. Prepare install directory
if (Test-Path $InstallDir) {
    Write-Step "Existing installation found at $InstallDir, updating..."
    $tmpUpdate = Join-Path $env:TEMP ("cytv-update-" + [guid]::NewGuid().ToString("N").Substring(0,8))
    New-Item -ItemType Directory -Path $tmpUpdate -Force | Out-Null
    Invoke-WebRequest -Uri $RepoZip -OutFile (Join-Path $tmpUpdate "src.zip") -UseBasicParsing
    Expand-Archive -Path (Join-Path $tmpUpdate "src.zip") -DestinationPath $tmpUpdate -Force
    $extracted = Join-Path $tmpUpdate "CYTV-main"
    Get-ChildItem -Path $extracted -Force | ForEach-Object {
        $dest = Join-Path $InstallDir $_.Name
        if ($_.Name -in @("start-cytv.bat","server-run.bat","sources.json",".next")) { return }
        if (Test-Path $dest) { Remove-Item -Path $dest -Recurse -Force }
        Copy-Item -Path $_.FullName -Destination $dest -Recurse -Force
    }
    Remove-Item -Path $tmpUpdate -Recurse -Force
} else {
    Write-Step "Downloading CYTV source to $InstallDir ..."
    $tmp = Join-Path $env:TEMP ("cytv-" + [guid]::NewGuid().ToString("N").Substring(0,8))
    New-Item -ItemType Directory -Path $tmp -Force | Out-Null
    Invoke-WebRequest -Uri $RepoZip -OutFile (Join-Path $tmp "src.zip") -UseBasicParsing
    Expand-Archive -Path (Join-Path $tmp "src.zip") -DestinationPath $tmp -Force
    Move-Item -Path (Join-Path $tmp "CYTV-main") -Destination $InstallDir
    Remove-Item -Path $tmp -Recurse -Force
}

# 2. Ensure Node.js 18+
$nodeCmd = Get-Command node -ErrorAction SilentlyContinue
$needNode = $true
if ($nodeCmd) {
    try {
        $ver = [int]((& node -v) -replace '^v','' -split '\.')[0]
        if ($ver -ge 18) { $needNode = $false }
    } catch {}
}
$nodeBinDir = ""
if ($needNode) {
    $nodeHome = Join-Path $env:LOCALAPPDATA "CYTV\node"
    $nodeExe = Join-Path $nodeHome "node.exe"
    if (-not (Test-Path $nodeExe)) {
        Write-Step "Node.js not found, downloading Node $NodeVer ..."
        $tmpNode = Join-Path $env:TEMP ("cytv-node-" + [guid]::NewGuid().ToString("N").Substring(0,8))
        New-Item -ItemType Directory -Path $tmpNode -Force | Out-Null
        try {
            Invoke-WebRequest -Uri $NodeZip -OutFile (Join-Path $tmpNode "node.zip") -UseBasicParsing
        } catch {
            Invoke-WebRequest -Uri "https://nodejs.org/dist/$NodeVer/node-$NodeVer-win-x64.zip" -OutFile (Join-Path $tmpNode "node.zip") -UseBasicParsing
        }
        Expand-Archive -Path (Join-Path $tmpNode "node.zip") -DestinationPath $tmpNode -Force
        New-Item -ItemType Directory -Path $nodeHome -Force | Out-Null
        Copy-Item -Path (Join-Path $tmpNode "node-$NodeVer-win-x64\*") -Destination $nodeHome -Recurse -Force
        Remove-Item -Path $tmpNode -Recurse -Force
    }
    $nodeBinDir = $nodeHome
    $env:PATH = "$nodeBinDir;$env:PATH"
}

# 3. Install dependencies and build
Push-Location $InstallDir
try {
    Write-Step "Installing dependencies (first time takes a few minutes)..."
    & npm install --no-audit --no-fund
    if ($LASTEXITCODE -ne 0) {
        Write-Step "Retrying with npmmirror registry..."
        & npm install --no-audit --no-fund --registry=https://registry.npmmirror.com
        if ($LASTEXITCODE -ne 0) { throw "npm install failed" }
    }

    Write-Step "Building CYTV..."
    $env:PASSWORD = $Password
    $env:PORT = "$Port"
    $env:CYTV_DIST_DIR = ".next"
    & npm run build
    if ($LASTEXITCODE -ne 0) { throw "npm run build failed" }
} finally {
    Pop-Location
}

# 4. Create launcher scripts
$pathLine = if ($nodeBinDir) { "set `"PATH=$nodeBinDir;%PATH%`"" } else { "" }
$serverBat = @"
@echo off
title CYTV Server (close this window to stop)
cd /d "%~dp0"
if "%PASSWORD%"=="" set "PASSWORD=$Password"
if "%PORT%"=="" set "PORT=$Port"
$pathLine
node "%~dp0node_modules\next\dist\bin\next" start -p %PORT%
echo.
echo Server stopped.
pause
"@
Set-Content -Path (Join-Path $InstallDir "server-run.bat") -Value $serverBat -Encoding Default

$startBat = @"
@echo off
cd /d "%~dp0"
set "PASSWORD=$Password"
set "PORT=$Port"
$pathLine
echo Starting CYTV...
powershell -NoProfile -Command "try { Invoke-WebRequest -Uri 'http://127.0.0.1:%PORT%/api/status' -TimeoutSec 2 -UseBasicParsing | Out-Null; exit 0 } catch { exit 1 }" >nul 2>nul
if errorlevel 1 (
    start "CYTV Server" /min "%~dp0server-run.bat"
) else (
    echo CYTV is already running.
)
for /L %%i in (1,1,30) do (
    powershell -NoProfile -Command "try { Invoke-WebRequest -Uri 'http://127.0.0.1:%PORT%/api/status' -TimeoutSec 2 -UseBasicParsing | Out-Null; exit 0 } catch { exit 1 }" >nul 2>nul
    if not errorlevel 1 goto :ready
    ping -n 2 127.0.0.1 >nul
)
echo Startup timed out. Check server-run.bat output for errors.
pause
exit /b 1
:ready
echo Ready: http://127.0.0.1:%PORT%   Password: %PASSWORD%
start "" "http://127.0.0.1:%PORT%"
ping -n 3 127.0.0.1 >nul
"@
Set-Content -Path (Join-Path $InstallDir "start-cytv.bat") -Value $startBat -Encoding Default

# 5. Desktop shortcut
if (-not $NoShortcut) {
    Write-Step "Creating desktop shortcut..."
    $desktop = [Environment]::GetFolderPath("Desktop")
    $lnk = Join-Path $desktop "CYTV.lnk"
    $ws = New-Object -ComObject WScript.Shell
    $sc = $ws.CreateShortcut($lnk)
    $sc.TargetPath = Join-Path $InstallDir "start-cytv.bat"
    $sc.WorkingDirectory = $InstallDir
    $sc.IconLocation = (Join-Path $InstallDir "public\favicon.ico") + ",0"
    $sc.Description = "CYTV - Local video aggregator"
    $sc.Save()
}

# 6. Launch
if (-not $NoLaunch) {
    Write-Step "Starting CYTV..."
    Start-Process -FilePath (Join-Path $InstallDir "start-cytv.bat") -WorkingDirectory $InstallDir
}

$summary = @'

========== CYTV READY ==========
URL      : http://127.0.0.1:<PORT>
PASSWORD : <PASSWORD>
Folder   : <INSTALLDIR>
Shortcut : Desktop\CYTV.lnk
Project  : <REPO>

First use: open Settings -> Source Manager -> Add API, and add your own
legal Apple CMS source (https://example.com/api.php/provide/vod).
'@
$summary = $summary.Replace('<PORT>', "$Port").Replace('<PASSWORD>', $Password).Replace('<INSTALLDIR>', $InstallDir).Replace('<REPO>', $RepoUrl)
Write-Host $summary -ForegroundColor Green
