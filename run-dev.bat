@echo off
REM QuickBooks ETL Service Development Runner for Command Prompt
REM This script runs the service in development mode for testing and debugging

echo QuickBooks ETL Service Development Runner
echo =========================================
echo.

REM Check if .NET 9 is installed
echo Checking .NET 9 installation...
dotnet --version >nul 2>&1
if %errorLevel% neq 0 (
    echo .NET not found. Please install .NET 9 SDK
    pause
    exit /b 1
)

for /f "tokens=*" %%i in ('dotnet --version') do set DOTNET_VERSION=%%i
echo .NET found: %DOTNET_VERSION%

REM Build the project
echo.
echo Building the project...
dotnet build -c Debug
if %errorLevel% neq 0 (
    echo Build failed!
    pause
    exit /b 1
)
echo Build successful!

REM Check if development configuration exists
echo.
echo Checking development configuration...
if exist "appsettings.Development.json" (
    echo Development configuration found
) else (
    echo Warning: Development configuration not found. Using default configuration.
)

REM Check if QuickBooks Desktop is running
echo.
echo Checking QuickBooks Desktop...
tasklist /FI "IMAGENAME eq QBW*" 2>NUL | find /I /N "QBW" >nul
if %errorLevel%==0 (
    echo QuickBooks Desktop is running
) else (
    echo Warning: QuickBooks Desktop is not running. The service may not be able to connect.
    echo Please start QuickBooks Desktop before running the service.
)

REM Run the service in development mode
echo.
echo Starting QuickBooks ETL Service in development mode...
echo Press Ctrl+C to stop the service
echo.

dotnet run --environment Development

echo.
echo Development session ended.
pause
