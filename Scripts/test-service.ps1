# QuickBooks ETL Service Test Script
# This script tests the service configuration and connectivity

param(
    [string]$Configuration = "Release",
    [string]$TestDurationMinutes = 2
)

Write-Host "QuickBooks ETL Service - Test Script" -ForegroundColor Green
Write-Host "====================================" -ForegroundColor Green

# Check if executable exists
$exePath = ".\bin\$Configuration\net9.0\QuickBooksETLService.exe"
if (-not (Test-Path $exePath))
{
    Write-Host "Executable not found. Building project first..." -ForegroundColor Yellow
    dotnet build -c $Configuration
    if ($LASTEXITCODE -ne 0)
    {
        Write-Error "Build failed. Cannot run tests."
        exit 1
    }
}

# Check configuration
Write-Host "`nChecking configuration..." -ForegroundColor Yellow
$configPath = ".\appsettings.json"
if (Test-Path $configPath)
{
    $config = Get-Content $configPath | ConvertFrom-Json
    Write-Host "✓ Configuration file found" -ForegroundColor Green
    Write-Host "  Webhook URL: $($config.QuickBooksETL.WebhookUrl)" -ForegroundColor Cyan
    Write-Host "  Polling Interval: $($config.QuickBooksETL.PollingIntervalMinutes) minutes" -ForegroundColor Cyan
    Write-Host "  Log Level: $($config.QuickBooksETL.LogLevel)" -ForegroundColor Cyan
}
else
{
    Write-Warning "Configuration file not found: $configPath"
}

# Test webhook connectivity
Write-Host "`nTesting webhook connectivity..." -ForegroundColor Yellow
$webhookUrl = $config.QuickBooksETL.WebhookUrl
try
{
    $response = Invoke-WebRequest -Uri $webhookUrl -Method GET -TimeoutSec 10 -ErrorAction Stop
    Write-Host "✓ Webhook endpoint is accessible (Status: $($response.StatusCode))" -ForegroundColor Green
}
catch
{
    Write-Warning "✗ Webhook endpoint test failed: $($_.Exception.Message)"
    Write-Host "  This may be normal if the endpoint requires specific data or authentication" -ForegroundColor Yellow
}

# Test QuickBooks Desktop connectivity
Write-Host "`nTesting QuickBooks Desktop connectivity..." -ForegroundColor Yellow
$qbProcesses = Get-Process -Name "QBW32" -ErrorAction SilentlyContinue
if ($qbProcesses)
{
    Write-Host "✓ QuickBooks Desktop is running" -ForegroundColor Green
    Write-Host "  Process ID: $($qbProcesses[0].Id)" -ForegroundColor Cyan
}
else
{
    Write-Warning "✗ QuickBooks Desktop is not running"
    Write-Host "  Please start QuickBooks Desktop before running the service" -ForegroundColor Yellow
}

# Run service in test mode
Write-Host "`nRunning service in test mode for $TestDurationMinutes minutes..." -ForegroundColor Yellow
Write-Host "Press Ctrl+C to stop the test early" -ForegroundColor Cyan

$startTime = Get-Date
$process = Start-Process -FilePath $exePath -NoNewWindow -PassThru

try
{
    # Monitor the process
    while (-not $process.HasExited -and (Get-Date).Subtract($startTime).TotalMinutes -lt $TestDurationMinutes)
    {
        Start-Sleep -Seconds 5
        
        # Check if process is still running
        if ($process.HasExited)
        {
            Write-Host "`nService process exited unexpectedly" -ForegroundColor Red
            Write-Host "Exit code: $($process.ExitCode)" -ForegroundColor Yellow
            break
        }
        
        $elapsed = [math]::Round((Get-Date).Subtract($startTime).TotalSeconds, 0)
        Write-Host "Service running... $elapsed seconds elapsed" -ForegroundColor Green
    }
    
    if (-not $process.HasExited)
    {
        Write-Host "`nTest duration completed. Stopping service..." -ForegroundColor Yellow
        $process.Kill()
        $process.WaitForExit(5000)
    }
}
catch
{
    Write-Host "`nTest interrupted: $($_.Exception.Message)" -ForegroundColor Yellow
    if (-not $process.HasExited)
    {
        $process.Kill()
    }
}

# Check logs
Write-Host "`nChecking recent logs..." -ForegroundColor Yellow
try
{
    $logs = Get-WinEvent -LogName Application -FilterHashtable @{ProviderName="QuickBooksETLService"} -MaxEvents 5 -ErrorAction SilentlyContinue
    if ($logs)
    {
        Write-Host "Recent service logs:" -ForegroundColor Cyan
        $logs | ForEach-Object {
            $time = $_.TimeCreated.ToString("HH:mm:ss")
            $level = $_.LevelDisplayName
            $message = $_.Message
            Write-Host "  [$time] [$level] $message" -ForegroundColor White
        }
    }
    else
    {
        Write-Host "No recent logs found" -ForegroundColor Yellow
    }
}
catch
{
    Write-Host "Could not retrieve logs: $($_.Exception.Message)" -ForegroundColor Yellow
}

Write-Host "`nTest completed!" -ForegroundColor Green
Write-Host "`nNext steps:" -ForegroundColor Cyan
Write-Host "1. Review the logs above for any errors" -ForegroundColor White
Write-Host "2. If everything looks good, install the service:" -ForegroundColor White
Write-Host "   .\Scripts\install-service.ps1" -ForegroundColor White
Write-Host "3. Start the service:" -ForegroundColor White
Write-Host "   .\Scripts\manage-service.ps1 -Action start" -ForegroundColor White
