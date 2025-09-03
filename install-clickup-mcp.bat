@echo off
setlocal enabledelayedexpansion

echo ================================================
echo ClickUp MCP Server Installation for Claude Desktop
echo ================================================
echo.

REM Check if Node.js is installed
where node >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: Node.js is not installed. Please install Node.js first.
    echo        Visit: https://nodejs.org/
    pause
    exit /b 1
)

for /f "tokens=*" %%i in ('node --version') do set NODE_VERSION=%%i
echo OK: Node.js is installed ^(version: %NODE_VERSION%^)

REM Set configuration directory
set "CONFIG_DIR=%APPDATA%\Claude"
echo Config directory: %CONFIG_DIR%
echo.

REM Set installation directory
set "INSTALL_DIR=%USERPROFILE%\.clickup-mcp-server"
echo Installing ClickUp MCP server to: %INSTALL_DIR%

REM Create directory if it doesn't exist
if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%"
cd /d "%INSTALL_DIR%"

REM Initialize npm project if needed
if not exist "package.json" (
    call npm init -y >nul 2>&1
)

REM Install the ClickUp MCP server
echo Installing @chykalophia/clickup-mcp-server...
call npm install @chykalophia/clickup-mcp-server@latest

echo OK: ClickUp MCP server installed successfully
echo.

REM Get API token
set "API_TOKEN=%1"
if "%API_TOKEN%"=="" (
    echo ================================================
    echo IMPORTANT: ClickUp API Token Required
    echo ================================================
    echo.
    echo You need a ClickUp API token to use this server.
    echo To get your token:
    echo 1. Go to ClickUp Settings - Apps
    echo 2. Generate a Personal API Token
    echo.
    set /p API_TOKEN=Enter your ClickUp API token: 
)

REM Create Claude config directory if it doesn't exist
if not exist "%CONFIG_DIR%" mkdir "%CONFIG_DIR%"

REM Set server path
set "SERVER_PATH=%INSTALL_DIR%\node_modules\@chykalophia\clickup-mcp-server\build\index.js"

REM Create configuration file
set "CONFIG_FILE=%CONFIG_DIR%\claude_desktop_config.json"

REM Check if config exists and backup
if exist "%CONFIG_FILE%" (
    echo Backing up existing configuration...
    copy "%CONFIG_FILE%" "%CONFIG_FILE%.backup" >nul
)

REM Create the configuration
echo Creating configuration...
(
echo {
echo   "mcpServers": {
echo     "clickup": {
echo       "command": "node",
echo       "args": ["%SERVER_PATH:\=/%"],
echo       "env": {
echo         "CLICKUP_API_TOKEN": "%API_TOKEN%"
echo       }
echo     }
echo   }
echo }
) > "%CONFIG_FILE%"

echo OK: Configuration created successfully

REM Create update token script
set "UPDATE_SCRIPT=%INSTALL_DIR%\update-token.bat"
(
echo @echo off
echo set "CONFIG_FILE=%CONFIG_DIR%\claude_desktop_config.json"
echo if "%%1"=="" ^(
echo     echo Usage: update-token.bat YOUR_NEW_API_TOKEN
echo     exit /b 1
echo ^)
echo.
echo set "NEW_TOKEN=%%1"
echo powershell -Command "$json = Get-Content '%CONFIG_FILE%' | ConvertFrom-Json; $json.mcpServers.clickup.env.CLICKUP_API_TOKEN = '%NEW_TOKEN%'; $json | ConvertTo-Json -Depth 10 | Set-Content '%CONFIG_FILE%'"
echo echo Token updated successfully
) > "%UPDATE_SCRIPT%"

echo.
echo ================================================
echo Installation Complete!
echo ================================================
echo.
echo Next steps:
echo 1. Completely quit Claude Desktop
echo 2. Reopen Claude Desktop
echo 3. Check the Developer section - ClickUp should appear as connected
echo.
echo Your configuration has been saved to:
echo    %CONFIG_FILE%
echo.
echo To update your API token later, run:
echo    %UPDATE_SCRIPT% YOUR_NEW_TOKEN
echo.
echo ClickUp MCP server installed at:
echo    %INSTALL_DIR%
echo.
pause