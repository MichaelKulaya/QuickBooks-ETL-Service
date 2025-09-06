# QuickBooks ETL Service Installation Script
# Run this script as Administrator

param(
    [string]$ServiceName = "QuickBooksETLService",
    [string]$DisplayName = "QuickBooks ETL Service",
    [string]$Description = "Windows Service for integrating QuickBooks Desktop with ETL webhook API",
    [string]$ExecutablePath = "",
    [string]$StartType = "Automatic"
)

# Check if running as Administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator"))
{
    Write-Error "This script must be run as Administrator. Please run PowerShell as Administrator and try again."
    exit 1
}

# Get the executable path if not provided
if ([string]::IsNullOrEmpty($ExecutablePath))
{
    $ExecutablePath = Join-Path $PSScriptRoot "..\bin\Release\net9.0\QuickBooksETLService.exe"
}

# Check if executable exists
if (-not (Test-Path $ExecutablePath))
{
    Write-Error "Executable not found at: $ExecutablePath"
    Write-Host "Please build the project first using: dotnet build -c Release"
    exit 1
}

Write-Host "Installing Windows Service..." -ForegroundColor Green
Write-Host "Service Name: $ServiceName" -ForegroundColor Yellow
Write-Host "Display Name: $DisplayName" -ForegroundColor Yellow
Write-Host "Executable Path: $ExecutablePath" -ForegroundColor Yellow

try
{
    # Stop and remove existing service if it exists
    $existingService = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
    if ($existingService)
    {
        Write-Host "Stopping existing service..." -ForegroundColor Yellow
        Stop-Service -Name $ServiceName -Force -ErrorAction SilentlyContinue
        
        Write-Host "Removing existing service..." -ForegroundColor Yellow
        sc.exe delete $ServiceName
        Start-Sleep -Seconds 2
    }

    # Create the service
    Write-Host "Creating new service..." -ForegroundColor Yellow
    New-Service -Name $ServiceName -BinaryPathName $ExecutablePath -DisplayName $DisplayName -Description $Description -StartupType $StartType

    Write-Host "Service installed successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "To start the service, run:" -ForegroundColor Cyan
    Write-Host "  Start-Service -Name $ServiceName" -ForegroundColor White
    Write-Host ""
    Write-Host "To check service status, run:" -ForegroundColor Cyan
    Write-Host "  Get-Service -Name $ServiceName" -ForegroundColor White
    Write-Host ""
    Write-Host "To view service logs, check the Windows Event Viewer under:" -ForegroundColor Cyan
    Write-Host "  Windows Logs > Application" -ForegroundColor White
}
catch
{
    Write-Error "Failed to install service: $($_.Exception.Message)"
    exit 1
}
