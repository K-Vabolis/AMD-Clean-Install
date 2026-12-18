@echo off
setlocal EnableDelayedExpansion
title AMD GPU Clean Install

:: ---------- Run as admin (automatic) ----------
net session >nul 2>&1
if errorlevel 1 (
    if "%~1"=="" (
        powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    ) else (
        powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -ArgumentList '%~1' -Verb RunAs"
    )
    exit /b
)

cd /d "%~dp0"
if /i "%~1"=="stage2" goto stage2

:: =====================================================
::  STAGE 1: download, remove old driver, restart
:: =====================================================
set "REF=https://www.amd.com/en/support/download/drivers.html"
set "UA=Mozilla/5.0 (Windows NT 10.0; Win64; x64)"
set "DDU="

echo ============================================
echo   AMD GPU CLEAN INSTALL  (fully automatic)
echo ============================================
echo.
echo Steps: download DDU + AMD driver, remove old driver,
echo restart, install new driver. Nothing to click.
echo.
echo Save your work and close games now.
echo Starting in 10 seconds... close this window to cancel.
timeout /t 10

:: ---------- Get DDU (download + silent install) ----------
call :findddu
if not defined DDU (
    echo.
    echo Downloading DDU...
    set "OKD="
    for %%V in (18.1.6.3 18.1.6.1 18.1.5.7 18.1.5.3) do if not defined OKD (
        curl.exe -L -f -sS -A "!UA!" -o "DDU_setup.exe" "https://www.wagnardsoft.com/DDU/download/DDU%%20v%%V_setup.exe"
        if errorlevel 1 (
            if exist "DDU_setup.exe" del "DDU_setup.exe"
        ) else (
            set "OKD=1"
        )
    )
    if exist "DDU_setup.exe" (
        echo Installing DDU...
        start /wait "" "DDU_setup.exe" /S
    ) else (
        echo Trying winget...
        winget install -e --id Wagnardsoft.DisplayDriverUninstaller --silent --accept-package-agreements --accept-source-agreements
    )
    call :findddu
)
if not defined DDU (
    echo [ERROR] Could not get DDU. Check your internet and run again.
    pause
    exit /b 1
)
echo DDU ready: !DDU!

:: ---------- Download AMD driver ----------
if not exist "AMD_driver.exe" (
    echo.
    echo Downloading AMD driver ^(big file, please wait^)...
    set "GOT="
    for %%U in (
        "https://drivers.amd.com/drivers/whql-amd-software-adrenalin-edition-26.12.1-win11-c.exe"
        "https://drivers.amd.com/drivers/whql-amd-software-adrenalin-edition-26.12.1-win11-d.exe"
        "https://drivers.amd.com/drivers/whql-amd-software-adrenalin-edition-26.12.1-win11-b.exe"
        "https://drivers.amd.com/drivers/whql-amd-software-adrenalin-edition-26.12.1-win11-a.exe"
        "https://drivers.amd.com/drivers/whql-amd-software-adrenalin-edition-26.11.2-win11-c.exe"
    ) do if not defined GOT (
        echo Trying %%~nxU
        curl.exe -L -f -# -A "!UA!" -e "!REF!" -o "AMD_driver.exe" %%U
        if errorlevel 1 (
            if exist "AMD_driver.exe" del "AMD_driver.exe"
        ) else (
            set "GOT=1"
        )
    )
)
if not exist "AMD_driver.exe" (
    echo [ERROR] Could not download the AMD driver. Check your internet and run again.
    pause
    exit /b 1
)
echo AMD driver ready.

:: ---------- Schedule stage 2 (runs after the restart, as admin) ----------
schtasks /create /tn "AMDDriverInstall" /tr "\"%~f0\" stage2" /sc onlogon /rl highest /f >nul
if errorlevel 1 (
    echo [ERROR] Could not schedule the install step.
    pause
    exit /b 1
)

:: ---------- Remove the AMD driver and restart ----------
echo.
echo Removing the old AMD driver. The PC will restart now...
start /wait "" "!DDU!" -silent -nosafemodemsg -preventwinupdate -cleanamd -restart

echo.
echo DDU finished. If the PC does not restart by itself, restart it now.
pause
exit /b 0

:: =====================================================
::  STAGE 2: runs by itself after the restart
:: =====================================================
:stage2
title Installing AMD driver...
echo Installing the AMD driver. Please wait, the screen may flicker.
timeout /t 20 /nobreak >nul
if exist "AMD_driver.exe" (
    start /wait "" "AMD_driver.exe" -install
)
schtasks /delete /tn "AMDDriverInstall" /f >nul 2>&1
echo.
echo Done. Restart the PC once more to finish.
timeout /t 30
exit /b 0

:findddu
for /r "%~dp0" %%F in (*.exe) do (
    if /i "%%~nxF"=="Display Driver Uninstaller.exe" set "DDU=%%F"
)
if not defined DDU if exist "%ProgramFiles%\Display Driver Uninstaller\Display Driver Uninstaller.exe" set "DDU=%ProgramFiles%\Display Driver Uninstaller\Display Driver Uninstaller.exe"
if not defined DDU if exist "%ProgramFiles(x86)%\Display Driver Uninstaller\Display Driver Uninstaller.exe" set "DDU=%ProgramFiles(x86)%\Display Driver Uninstaller\Display Driver Uninstaller.exe"
if not defined DDU for /d %%D in ("%ProgramFiles%\Display Driver Uninstaller*") do if exist "%%D\Display Driver Uninstaller.exe" set "DDU=%%D\Display Driver Uninstaller.exe"
exit /b 0
