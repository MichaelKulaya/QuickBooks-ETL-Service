# QuickBooks ETL Service Development Runner
# This script runs the service in development mode for testing and debugging

param(
    [switch]$Build = $true,
    [switch]$Verbose = $false
)

Write-Host "QuickBooks ETL Service Development Runner" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""

# Check if .NET 9 is installed
Write-Host "Checking .NET 9 installation..." -ForegroundColor Yellow
try {
    $dotnetVersion = dotnet --version
    if ($dotnetVersion -match "^9\.") {
        Write-Host "✓ .NET 9 found: $dotnetVersion" -ForegroundColor Green
    } else {
        Write-Host "✗ .NET 9 not found. Please install .NET 9 SDK" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "✗ .NET not found. Please install .NET 9 SDK" -ForegroundColor Red
    exit 1
}

# Build the project if requested
if ($Build) {
    Write-Host "`nBuilding the project..." -ForegroundColor Yellow
    try {
        dotnet build -c Debug
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✓ Build successful" -ForegroundColor Green
        } else {
            Write-Host "✗ Build failed" -ForegroundColor Red
            exit 1
        }
    } catch {
        Write-Host "✗ Build failed: $($_.Exception.Message)" -ForegroundColor Red
        exit 1
    }
}

# Check if development configuration exists
Write-Host "`nChecking development configuration..." -ForegroundColor Yellow
if (Test-Path "appsettings.Development.json") {
    Write-Host "✓ Development configuration found" -ForegroundColor Green
} else {
    Write-Host "⚠ Development configuration not found. Using default configuration." -ForegroundColor Yellow
}

# Check if QuickBooks Desktop is running
Write-Host "`nChecking QuickBooks Desktop..." -ForegroundColor Yellow
$qbProcesses = Get-Process -Name "QBW*" -ErrorAction SilentlyContinue
if ($qbProcesses) {
    Write-Host "✓ QuickBooks Desktop is running" -ForegroundColor Green
} else {
    Write-Host "⚠ QuickBooks Desktop is not running. The service may not be able to connect." -ForegroundColor Yellow
    Write-Host "  Please start QuickBooks Desktop before running the service." -ForegroundColor Gray
}

# Run the service in development mode
Write-Host "`nStarting QuickBooks ETL Service in development mode..." -ForegroundColor Yellow
Write-Host "Press Ctrl+C to stop the service" -ForegroundColor Gray
Write-Host ""

try {
    if ($Verbose) {
        dotnet run --environment Development --verbosity normal
    } else {
        dotnet run --environment Development
    }
} catch {
    Write-Host "`nService stopped: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`nDevelopment session ended." -ForegroundColor Green
