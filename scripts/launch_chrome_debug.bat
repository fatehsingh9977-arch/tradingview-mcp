@echo off
REM Launch Google Chrome (or Edge/Brave) on Windows with Chrome DevTools
REM Protocol enabled and open TradingView web at tradingview.com/chart.
REM
REM Usage: scripts\launch_chrome_debug.bat [port] [url]
REM
REM Uses an isolated user-data-dir so it does not disturb your normal Chrome
REM profile. Chrome refuses --remote-debugging-port when run against an
REM already-running profile, so a separate profile dir is required.

set PORT=%1
if "%PORT%"=="" set PORT=9222

set URL=%2
if "%URL%"=="" set URL=https://www.tradingview.com/chart/

set "PROFILE_DIR=%TRADINGVIEW_MCP_CHROME_PROFILE%"
if "%PROFILE_DIR%"=="" set "PROFILE_DIR=%USERPROFILE%\.tradingview-mcp-chrome"

set "CHROME="
if exist "%PROGRAMFILES%\Google\Chrome\Application\chrome.exe" set "CHROME=%PROGRAMFILES%\Google\Chrome\Application\chrome.exe"
if "%CHROME%"=="" if exist "%PROGRAMFILES(x86)%\Google\Chrome\Application\chrome.exe" set "CHROME=%PROGRAMFILES(x86)%\Google\Chrome\Application\chrome.exe"
if "%CHROME%"=="" if exist "%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe" set "CHROME=%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe"
if "%CHROME%"=="" if exist "%PROGRAMFILES%\Microsoft\Edge\Application\msedge.exe" set "CHROME=%PROGRAMFILES%\Microsoft\Edge\Application\msedge.exe"
if "%CHROME%"=="" if exist "%PROGRAMFILES(x86)%\Microsoft\Edge\Application\msedge.exe" set "CHROME=%PROGRAMFILES(x86)%\Microsoft\Edge\Application\msedge.exe"
if "%CHROME%"=="" if exist "%LOCALAPPDATA%\BraveSoftware\Brave-Browser\Application\brave.exe" set "CHROME=%LOCALAPPDATA%\BraveSoftware\Brave-Browser\Application\brave.exe"

if "%CHROME%"=="" (
    for /f "tokens=*" %%i in ('where chrome.exe 2^>nul') do set "CHROME=%%i"
)

if "%CHROME%"=="" (
    echo Error: no Chrome/Edge/Brave found in standard locations.
    echo Install one or launch manually:
    echo   "C:\path\to\chrome.exe" --remote-debugging-port=%PORT% --user-data-dir="%PROFILE_DIR%" %URL%
    exit /b 1
)

if not exist "%PROFILE_DIR%" mkdir "%PROFILE_DIR%"

echo Found: %CHROME%
echo Launching with --remote-debugging-port=%PORT% ...
echo Profile dir: %PROFILE_DIR%
start "" "%CHROME%" --remote-debugging-port=%PORT% --user-data-dir="%PROFILE_DIR%" --no-first-run --no-default-browser-check %URL%

echo Waiting for CDP...
set /a TRIES=0
:check
set /a TRIES+=1
curl -s http://localhost:%PORT%/json/version >nul 2>&1
if %errorlevel% neq 0 (
    if %TRIES% GEQ 20 (
        echo Warning: CDP not responding after 20s. Chrome may still be loading.
        exit /b 0
    )
    timeout /t 1 /nobreak >nul
    goto check
)

echo.
echo CDP ready at http://localhost:%PORT%
curl -s http://localhost:%PORT%/json/version
echo.
