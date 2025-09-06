# QuickBooks ETL Service Uninstallation Script
# Run this script as Administrator

param(
    [string]$ServiceName = "QuickBooksETLService"
)

# Check if running as Administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator"))
{
    Write-Error "This script must be run as Administrator. Please run PowerShell as Administrator and try again."
    exit 1
}

Write-Host "Uninstalling Windows Service..." -ForegroundColor Green
Write-Host "Service Name: $ServiceName" -ForegroundColor Yellow

try
{
    # Check if service exists
    $service = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
    if (-not $service)
    {
        Write-Host "Service '$ServiceName' not found." -ForegroundColor Yellow
        exit 0
    }

    # Stop the service if it's running
    if ($service.Status -eq 'Running')
    {
        Write-Host "Stopping service..." -ForegroundColor Yellow
        Stop-Service -Name $ServiceName -Force
        Start-Sleep -Seconds 3
    }

    # Remove the service
    Write-Host "Removing service..." -ForegroundColor Yellow
    sc.exe delete $ServiceName

    if ($LASTEXITCODE -eq 0)
    {
        Write-Host "Service uninstalled successfully!" -ForegroundColor Green
    }
    else
    {
        Write-Error "Failed to uninstall service. Error code: $LASTEXITCODE"
        exit 1
    }
}
catch
{
    Write-Error "Failed to uninstall service: $($_.Exception.Message)"
    exit 1
}
