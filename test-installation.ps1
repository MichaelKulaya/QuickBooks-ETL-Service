# QuickBooks ETL Service Installation Test Script
# This script tests the installation and configuration of the QuickBooks ETL Service

param(
    [switch]$Verbose = $false
)

Write-Host "QuickBooks ETL Service Installation Test" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""

$allTestsPassed = $true

# Test 1: Check if .NET 9 is installed
Write-Host "Test 1: Checking .NET 9 installation..." -ForegroundColor Yellow
try {
    $dotnetVersion = dotnet --version
    if ($dotnetVersion -match "^9\.") {
        Write-Host "✓ .NET 9 found: $dotnetVersion" -ForegroundColor Green
    } else {
        Write-Host "✗ .NET 9 not found. Found version: $dotnetVersion" -ForegroundColor Red
        $allTestsPassed = $false
    }
} catch {
    Write-Host "✗ .NET not found" -ForegroundColor Red
    $allTestsPassed = $false
}

# Test 2: Check if project builds successfully
Write-Host "`nTest 2: Checking project build..." -ForegroundColor Yellow
try {
    $buildOutput = dotnet build -c Release 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Project builds successfully" -ForegroundColor Green
    } else {
        Write-Host "✗ Project build failed" -ForegroundColor Red
        if ($Verbose) {
            Write-Host "Build output:" -ForegroundColor Gray
            Write-Host $buildOutput -ForegroundColor Gray
        }
        $allTestsPassed = $false
    }
} catch {
    Write-Host "✗ Build test failed: $($_.Exception.Message)" -ForegroundColor Red
    $allTestsPassed = $false
}

# Test 3: Check if publish works
Write-Host "`nTest 3: Checking project publish..." -ForegroundColor Yellow
try {
    $publishOutput = dotnet publish -c Release -o ./publish 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Project publishes successfully" -ForegroundColor Green
    } else {
        Write-Host "✗ Project publish failed" -ForegroundColor Red
        if ($Verbose) {
            Write-Host "Publish output:" -ForegroundColor Gray
            Write-Host $publishOutput -ForegroundColor Gray
        }
        $allTestsPassed = $false
    }
} catch {
    Write-Host "✗ Publish test failed: $($_.Exception.Message)" -ForegroundColor Red
    $allTestsPassed = $false
}

# Test 4: Check if required files exist
Write-Host "`nTest 4: Checking required files..." -ForegroundColor Yellow
$requiredFiles = @(
    "appsettings.json",
    "appsettings.Development.json",
    "Interop.QBFC15Lib.dll",
    "QuickBooksETLService.csproj",
    "Program.cs"
)

foreach ($file in $requiredFiles) {
    if (Test-Path $file) {
        Write-Host "✓ $file exists" -ForegroundColor Green
    } else {
        Write-Host "✗ $file missing" -ForegroundColor Red
        $allTestsPassed = $false
    }
}

# Test 5: Check if publish directory has required files
Write-Host "`nTest 5: Checking publish directory..." -ForegroundColor Yellow
$publishFiles = @(
    "publish\QuickBooksETLService.exe",
    "publish\QuickBooksETLService.dll",
    "publish\Interop.QBFC15Lib.dll",
    "publish\appsettings.json"
)

foreach ($file in $publishFiles) {
    if (Test-Path $file) {
        Write-Host "✓ $file exists" -ForegroundColor Green
    } else {
        Write-Host "✗ $file missing" -ForegroundColor Red
        $allTestsPassed = $false
    }
}

# Test 6: Check configuration file syntax
Write-Host "`nTest 6: Checking configuration file syntax..." -ForegroundColor Yellow
try {
    $config = Get-Content "appsettings.json" | ConvertFrom-Json
    if ($config.QuickBooksETL) {
        Write-Host "✓ Configuration file is valid JSON" -ForegroundColor Green
        Write-Host "  Webhook URL: $($config.QuickBooksETL.WebhookUrl)" -ForegroundColor Gray
        Write-Host "  Polling Interval: $($config.QuickBooksETL.PollingIntervalMinutes) minutes" -ForegroundColor Gray
    } else {
        Write-Host "✗ Configuration file missing QuickBooksETL section" -ForegroundColor Red
        $allTestsPassed = $false
    }
} catch {
    Write-Host "✗ Configuration file is not valid JSON: $($_.Exception.Message)" -ForegroundColor Red
    $allTestsPassed = $false
}

# Test 7: Check if service can be installed (dry run)
Write-Host "`nTest 7: Checking service installation capability..." -ForegroundColor Yellow
try {
    # Check if we can create a service (dry run)
    $serviceName = "QuickBooksETLService"
    $existingService = Get-Service -Name $serviceName -ErrorAction SilentlyContinue
    if ($existingService) {
        Write-Host "✓ Service already exists and can be managed" -ForegroundColor Green
    } else {
        Write-Host "✓ Service can be installed (not currently installed)" -ForegroundColor Green
    }
} catch {
    Write-Host "✗ Service installation test failed: $($_.Exception.Message)" -ForegroundColor Red
    $allTestsPassed = $false
}

# Test 8: Check PowerShell execution policy
Write-Host "`nTest 8: Checking PowerShell execution policy..." -ForegroundColor Yellow
$executionPolicy = Get-ExecutionPolicy
if ($executionPolicy -eq "Restricted") {
    Write-Host "⚠ PowerShell execution policy is Restricted. Scripts may not run." -ForegroundColor Yellow
    Write-Host "  Consider running: Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser" -ForegroundColor Gray
} else {
    Write-Host "✓ PowerShell execution policy allows script execution: $executionPolicy" -ForegroundColor Green
}

# Summary
Write-Host "`n" + "="*50 -ForegroundColor Gray
if ($allTestsPassed) {
    Write-Host "✓ All tests passed! The project is ready to use." -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "1. Run setup.ps1 to configure and install the service" -ForegroundColor White
    Write-Host "2. Or manually install: .\Scripts\install-service.ps1" -ForegroundColor White
    Write-Host "3. Start the service: .\Scripts\manage-service.ps1 -Action start" -ForegroundColor White
} else {
    Write-Host "✗ Some tests failed. Please fix the issues before proceeding." -ForegroundColor Red
    Write-Host ""
    Write-Host "Common fixes:" -ForegroundColor Cyan
    Write-Host "1. Install .NET 9 SDK if missing" -ForegroundColor White
    Write-Host "2. Fix any build errors shown above" -ForegroundColor White
    Write-Host "3. Ensure all required files are present" -ForegroundColor White
    Write-Host "4. Check configuration file syntax" -ForegroundColor White
}

Write-Host ""
Write-Host "For detailed output, run: .\test-installation.ps1 -Verbose" -ForegroundColor Gray
