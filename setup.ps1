# QuickBooks ETL Service Setup Script
# This script helps set up the QuickBooks ETL Service for first-time users

param(
    [string]$WebhookUrl = "",
    [string]$PollingInterval = "5",
    [string]$QuickBooksAppName = "QuickBooks ETL Service",
    [string]$CompanyFile = "",
    [switch]$SkipBuild = $false,
    [switch]$SkipInstall = $false
)

Write-Host "QuickBooks ETL Service Setup" -ForegroundColor Green
Write-Host "=============================" -ForegroundColor Green
Write-Host ""

# Check if running as administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "This script requires administrator privileges. Please run PowerShell as Administrator." -ForegroundColor Red
    exit 1
}

# Check if .NET 9 is installed
Write-Host "Checking .NET 9 installation..." -ForegroundColor Yellow
try {
    $dotnetVersion = dotnet --version
    if ($dotnetVersion -match "^9\.") {
        Write-Host "✓ .NET 9 found: $dotnetVersion" -ForegroundColor Green
    } else {
        Write-Host "✗ .NET 9 not found. Please install .NET 9 SDK from https://dotnet.microsoft.com/download/dotnet/9.0" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "✗ .NET not found. Please install .NET 9 SDK from https://dotnet.microsoft.com/download/dotnet/9.0" -ForegroundColor Red
    exit 1
}

# Check if QuickBooks Desktop is installed
Write-Host "Checking QuickBooks Desktop installation..." -ForegroundColor Yellow
$qbPaths = @(
    "C:\Program Files\Intuit\QuickBooks",
    "C:\Program Files (x86)\Intuit\QuickBooks",
    "C:\Program Files\Intuit\IDN\QBSDK16.0"
)

$qbFound = $false
foreach ($path in $qbPaths) {
    if (Test-Path $path) {
        Write-Host "✓ QuickBooks found at: $path" -ForegroundColor Green
        $qbFound = $true
        break
    }
}

if (-not $qbFound) {
    Write-Host "⚠ QuickBooks Desktop not found in standard locations. Please ensure QuickBooks Desktop is installed." -ForegroundColor Yellow
}

# Configure appsettings.json
Write-Host "Configuring application settings..." -ForegroundColor Yellow

if ($WebhookUrl -eq "") {
    $WebhookUrl = Read-Host "Enter webhook URL (e.g., https://your-api.com/webhook/quickbooks)"
}

if ($CompanyFile -eq "") {
    $CompanyFile = Read-Host "Enter QuickBooks company file path (optional, press Enter to skip)"
}

# Update appsettings.json
$appsettingsPath = ".\appsettings.json"
if (Test-Path $appsettingsPath) {
    $config = Get-Content $appsettingsPath | ConvertFrom-Json
    $config.QuickBooksETL.WebhookUrl = $WebhookUrl
    $config.QuickBooksETL.PollingIntervalMinutes = [int]$PollingInterval
    $config.QuickBooksETL.QuickBooksAppName = $QuickBooksAppName
    if ($CompanyFile -ne "") {
        $config.QuickBooksETL.QuickBooksCompanyFile = $CompanyFile
    }
    
    $config | ConvertTo-Json -Depth 10 | Set-Content $appsettingsPath
    Write-Host "✓ Configuration updated" -ForegroundColor Green
} else {
    Write-Host "✗ appsettings.json not found" -ForegroundColor Red
    exit 1
}

# Build the project
if (-not $SkipBuild) {
    Write-Host "Building the project..." -ForegroundColor Yellow
    try {
        dotnet build -c Release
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

# Publish the project
Write-Host "Publishing the project..." -ForegroundColor Yellow
try {
    dotnet publish -c Release -o ./publish
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Publish successful" -ForegroundColor Green
    } else {
        Write-Host "✗ Publish failed" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "✗ Publish failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Install the service
if (-not $SkipInstall) {
    Write-Host "Installing Windows Service..." -ForegroundColor Yellow
    try {
        .\Scripts\install-service.ps1
        Write-Host "✓ Service installed successfully" -ForegroundColor Green
    } catch {
        Write-Host "✗ Service installation failed: $($_.Exception.Message)" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "Setup completed successfully!" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Start the service: .\Scripts\manage-service.ps1 -Action start" -ForegroundColor White
Write-Host "2. Check service status: .\Scripts\manage-service.ps1 -Action status" -ForegroundColor White
Write-Host "3. View logs: .\Scripts\manage-service.ps1 -Action logs" -ForegroundColor White
Write-Host "4. Monitor in Event Viewer: eventvwr.msc" -ForegroundColor White
Write-Host ""
Write-Host "For more information, see README.md" -ForegroundColor Cyan
