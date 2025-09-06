@echo off
REM QuickBooks ETL Service Setup Script for Command Prompt
REM This script helps set up the QuickBooks ETL Service for first-time users

echo QuickBooks ETL Service Setup
echo =============================
echo.

REM Check if running as administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo This script requires administrator privileges. Please run Command Prompt as Administrator.
    pause
    exit /b 1
)

REM Check if .NET 9 is installed
echo Checking .NET 9 installation...
dotnet --version >nul 2>&1
if %errorLevel% neq 0 (
    echo .NET not found. Please install .NET 9 SDK from https://dotnet.microsoft.com/download/dotnet/9.0
    pause
    exit /b 1
)

for /f "tokens=*" %%i in ('dotnet --version') do set DOTNET_VERSION=%%i
echo .NET found: %DOTNET_VERSION%

REM Check if QuickBooks Desktop is installed
echo Checking QuickBooks Desktop installation...
if exist "C:\Program Files\Intuit\QuickBooks" (
    echo QuickBooks found at: C:\Program Files\Intuit\QuickBooks
) else if exist "C:\Program Files (x86)\Intuit\QuickBooks" (
    echo QuickBooks found at: C:\Program Files (x86)\Intuit\QuickBooks
) else if exist "C:\Program Files\Intuit\IDN\QBSDK16.0" (
    echo QuickBooks SDK found at: C:\Program Files\Intuit\IDN\QBSDK16.0
) else (
    echo Warning: QuickBooks Desktop not found in standard locations.
    echo Please ensure QuickBooks Desktop is installed.
)

echo.
echo Configuration:
echo --------------

REM Get webhook URL
set /p WEBHOOK_URL="Enter webhook URL (e.g., https://your-api.com/webhook/quickbooks): "

REM Get polling interval
set /p POLLING_INTERVAL="Enter polling interval in minutes (default: 5): "
if "%POLLING_INTERVAL%"=="" set POLLING_INTERVAL=5

REM Get QuickBooks app name
set /p QB_APP_NAME="Enter QuickBooks app name (default: QuickBooks ETL Service): "
if "%QB_APP_NAME%"=="" set QB_APP_NAME=QuickBooks ETL Service

REM Get company file (optional)
set /p COMPANY_FILE="Enter QuickBooks company file path (optional, press Enter to skip): "

echo.
echo Building the project...
dotnet build -c Release
if %errorLevel% neq 0 (
    echo Build failed!
    pause
    exit /b 1
)
echo Build successful!

echo.
echo Publishing the project...
dotnet publish -c Release -o ./publish
if %errorLevel% neq 0 (
    echo Publish failed!
    pause
    exit /b 1
)
echo Publish successful!

echo.
echo Installing Windows Service...
powershell -ExecutionPolicy Bypass -File ".\Scripts\install-service.ps1"
if %errorLevel% neq 0 (
    echo Service installation failed!
    pause
    exit /b 1
)
echo Service installed successfully!

echo.
echo Setup completed successfully!
echo.
echo Next steps:
echo 1. Start the service: powershell -ExecutionPolicy Bypass -File ".\Scripts\manage-service.ps1" -Action start
echo 2. Check service status: powershell -ExecutionPolicy Bypass -File ".\Scripts\manage-service.ps1" -Action status
echo 3. View logs: powershell -ExecutionPolicy Bypass -File ".\Scripts\manage-service.ps1" -Action logs
echo 4. Monitor in Event Viewer: eventvwr.msc
echo.
echo For more information, see README.md
echo.
pause
