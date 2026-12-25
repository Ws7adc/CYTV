@echo off
cd /d "%~dp0"
echo === CYTVZ - Push to GitHub ===
echo.
echo 1) Create an EMPTY public repository on GitHub (e.g. cytvz)
echo 2) Paste its URL below, then enter your GitHub username and PAT when prompted
echo.
set /p REPO="Repo URL (https://github.com/USERNAME/cytvz.git): "
if "%REPO%"=="" goto :end
git remote remove origin 2>nul
git remote add origin "%REPO%"
git branch -M main
git push -u origin main
:end
echo.
pause
