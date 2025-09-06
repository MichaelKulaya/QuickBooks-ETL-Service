@echo off
REM QuickBooks ETL Service Installation Test Script for Command Prompt
REM This script tests the installation and configuration of the QuickBooks ETL Service

echo QuickBooks ETL Service Installation Test
echo =========================================
echo.

set ALL_TESTS_PASSED=1

REM Test 1: Check if .NET 9 is installed
echo Test 1: Checking .NET 9 installation...
dotnet --version >nul 2>&1
if %errorLevel% neq 0 (
    echo .NET not found
    set ALL_TESTS_PASSED=0
) else (
    for /f "tokens=*" %%i in ('dotnet --version') do set DOTNET_VERSION=%%i
    echo .NET found: %DOTNET_VERSION%
)

REM Test 2: Check if project builds successfully
echo.
echo Test 2: Checking project build...
dotnet build -c Release >nul 2>&1
if %errorLevel% neq 0 (
    echo Project build failed
    set ALL_TESTS_PASSED=0
) else (
    echo Project builds successfully
)

REM Test 3: Check if publish works
echo.
echo Test 3: Checking project publish...
dotnet publish -c Release -o ./publish >nul 2>&1
if %errorLevel% neq 0 (
    echo Project publish failed
    set ALL_TESTS_PASSED=0
) else (
    echo Project publishes successfully
)

REM Test 4: Check if required files exist
echo.
echo Test 4: Checking required files...
if exist "appsettings.json" (
    echo appsettings.json exists
) else (
    echo appsettings.json missing
    set ALL_TESTS_PASSED=0
)

if exist "appsettings.Development.json" (
    echo appsettings.Development.json exists
) else (
    echo appsettings.Development.json missing
    set ALL_TESTS_PASSED=0
)

if exist "Interop.QBFC15Lib.dll" (
    echo Interop.QBFC15Lib.dll exists
) else (
    echo Interop.QBFC15Lib.dll missing
    set ALL_TESTS_PASSED=0
)

if exist "QuickBooksETLService.csproj" (
    echo QuickBooksETLService.csproj exists
) else (
    echo QuickBooksETLService.csproj missing
    set ALL_TESTS_PASSED=0
)

if exist "Program.cs" (
    echo Program.cs exists
) else (
    echo Program.cs missing
    set ALL_TESTS_PASSED=0
)

REM Test 5: Check if publish directory has required files
echo.
echo Test 5: Checking publish directory...
if exist "publish\QuickBooksETLService.exe" (
    echo publish\QuickBooksETLService.exe exists
) else (
    echo publish\QuickBooksETLService.exe missing
    set ALL_TESTS_PASSED=0
)

if exist "publish\QuickBooksETLService.dll" (
    echo publish\QuickBooksETLService.dll exists
) else (
    echo publish\QuickBooksETLService.dll missing
    set ALL_TESTS_PASSED=0
)

if exist "publish\Interop.QBFC15Lib.dll" (
    echo publish\Interop.QBFC15Lib.dll exists
) else (
    echo publish\Interop.QBFC15Lib.dll missing
    set ALL_TESTS_PASSED=0
)

if exist "publish\appsettings.json" (
    echo publish\appsettings.json exists
) else (
    echo publish\appsettings.json missing
    set ALL_TESTS_PASSED=0
)

REM Summary
echo.
echo ==================================================
if %ALL_TESTS_PASSED%==1 (
    echo All tests passed! The project is ready to use.
    echo.
    echo Next steps:
    echo 1. Run setup.bat to configure and install the service
    echo 2. Or manually install: powershell -ExecutionPolicy Bypass -File ".\Scripts\install-service.ps1"
    echo 3. Start the service: powershell -ExecutionPolicy Bypass -File ".\Scripts\manage-service.ps1" -Action start
) else (
    echo Some tests failed. Please fix the issues before proceeding.
    echo.
    echo Common fixes:
    echo 1. Install .NET 9 SDK if missing
    echo 2. Fix any build errors shown above
    echo 3. Ensure all required files are present
    echo 4. Check configuration file syntax
)

echo.
pause
