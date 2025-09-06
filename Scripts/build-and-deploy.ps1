# QuickBooks ETL Service Build and Deploy Script
# This script builds the project and prepares it for deployment

param(
    [string]$Configuration = "Release",
    [string]$OutputPath = "./publish",
    [switch]$SkipBuild = $false,
    [switch]$SkipPublish = $false,
    [switch]$Clean = $false
)

Write-Host "QuickBooks ETL Service - Build and Deploy Script" -ForegroundColor Green
Write-Host "=================================================" -ForegroundColor Green

# Check if .NET 9 is installed
try
{
    $dotnetVersion = dotnet --version
    Write-Host "Using .NET version: $dotnetVersion" -ForegroundColor Yellow
    
    if ($dotnetVersion -notlike "9.*")
    {
        Write-Warning "This project requires .NET 9. Current version: $dotnetVersion"
        Write-Host "Please install .NET 9 from: https://dotnet.microsoft.com/download/dotnet/9.0" -ForegroundColor Red
        exit 1
    }
}
catch
{
    Write-Error ".NET is not installed or not in PATH. Please install .NET 9."
    exit 1
}

# Clean if requested
if ($Clean)
{
    Write-Host "Cleaning previous builds..." -ForegroundColor Yellow
    dotnet clean -c $Configuration
    if (Test-Path $OutputPath)
    {
        Remove-Item -Path $OutputPath -Recurse -Force
        Write-Host "Cleaned output directory: $OutputPath" -ForegroundColor Yellow
    }
}

# Build the project
if (-not $SkipBuild)
{
    Write-Host "Building project..." -ForegroundColor Yellow
    $buildResult = dotnet build -c $Configuration --no-restore
    
    if ($LASTEXITCODE -ne 0)
    {
        Write-Error "Build failed. Please check the errors above."
        exit 1
    }
    
    Write-Host "Build completed successfully!" -ForegroundColor Green
}

# Publish the project
if (-not $SkipPublish)
{
    Write-Host "Publishing project..." -ForegroundColor Yellow
    $publishResult = dotnet publish -c $Configuration -o $OutputPath --no-build
    
    if ($LASTEXITCODE -ne 0)
    {
        Write-Error "Publish failed. Please check the errors above."
        exit 1
    }
    
    Write-Host "Publish completed successfully!" -ForegroundColor Green
    Write-Host "Output directory: $OutputPath" -ForegroundColor Cyan
}

# Verify output
if (Test-Path $OutputPath)
{
    $exeFile = Join-Path $OutputPath "QuickBooksETLService.exe"
    if (Test-Path $exeFile)
    {
        Write-Host "Executable created: $exeFile" -ForegroundColor Green
        
        # Show file size
        $fileSize = (Get-Item $exeFile).Length
        $fileSizeMB = [math]::Round($fileSize / 1MB, 2)
        Write-Host "File size: $fileSizeMB MB" -ForegroundColor Cyan
    }
    else
    {
        Write-Warning "Executable not found in output directory"
    }
    
    # List important files
    Write-Host "`nImportant files in output directory:" -ForegroundColor Cyan
    Get-ChildItem -Path $OutputPath -Name | ForEach-Object {
        Write-Host "  $_" -ForegroundColor White
    }
}

Write-Host "`nNext steps:" -ForegroundColor Green
Write-Host "1. Install QBFC15Lib SDK (see SETUP.md)" -ForegroundColor White
Write-Host "2. Update appsettings.json with your configuration" -ForegroundColor White
Write-Host "3. Install the service: .\Scripts\install-service.ps1" -ForegroundColor White
Write-Host "4. Start the service: .\Scripts\manage-service.ps1 -Action start" -ForegroundColor White

Write-Host "`nBuild and deploy completed!" -ForegroundColor Green
