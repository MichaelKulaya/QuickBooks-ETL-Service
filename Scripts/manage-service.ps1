# QuickBooks ETL Service Management Script
# Run this script as Administrator for start/stop operations

param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("start", "stop", "restart", "status", "logs")]
    [string]$Action,
    [string]$ServiceName = "QuickBooksETLService"
)

# Check if running as Administrator for start/stop/restart operations
if ($Action -in @("start", "stop", "restart") -and -NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator"))
{
    Write-Error "This script must be run as Administrator for start/stop/restart operations."
    exit 1
}

try
{
    switch ($Action.ToLower())
    {
        "start"
        {
            Write-Host "Starting service '$ServiceName'..." -ForegroundColor Yellow
            Start-Service -Name $ServiceName
            Write-Host "Service started successfully!" -ForegroundColor Green
        }
        "stop"
        {
            Write-Host "Stopping service '$ServiceName'..." -ForegroundColor Yellow
            Stop-Service -Name $ServiceName -Force
            Write-Host "Service stopped successfully!" -ForegroundColor Green
        }
        "restart"
        {
            Write-Host "Restarting service '$ServiceName'..." -ForegroundColor Yellow
            Restart-Service -Name $ServiceName -Force
            Write-Host "Service restarted successfully!" -ForegroundColor Green
        }
        "status"
        {
            $service = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
            if ($service)
            {
                Write-Host "Service Status:" -ForegroundColor Cyan
                Write-Host "  Name: $($service.Name)" -ForegroundColor White
                Write-Host "  Display Name: $($service.DisplayName)" -ForegroundColor White
                Write-Host "  Status: $($service.Status)" -ForegroundColor White
                Write-Host "  Start Type: $($service.StartType)" -ForegroundColor White
            }
            else
            {
                Write-Host "Service '$ServiceName' not found." -ForegroundColor Red
            }
        }
        "logs"
        {
            Write-Host "Recent service logs:" -ForegroundColor Cyan
            Get-WinEvent -LogName Application -FilterHashtable @{ProviderName="QuickBooksETLService"} -MaxEvents 10 | 
                ForEach-Object {
                    $time = $_.TimeCreated.ToString("yyyy-MM-dd HH:mm:ss")
                    $level = $_.LevelDisplayName
                    $message = $_.Message
                    Write-Host "[$time] [$level] $message" -ForegroundColor White
                }
        }
    }
}
catch
{
    Write-Error "Failed to $Action service: $($_.Exception.Message)"
    exit 1
}
