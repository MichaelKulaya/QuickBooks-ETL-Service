# QuickBooks ETL Service - Project Summary

## Overview
This project is a Windows Service built with .NET 9 that integrates QuickBooks Desktop with an ETL webhook API. It continuously monitors QuickBooks Desktop for new invoices and sends them to a configured webhook endpoint.

## Project Status
✅ **Ready for Production** - The project has been successfully configured and tested.

## Key Features
- **Windows Service**: Runs as a background service on Windows 10
- **QuickBooks Desktop Integration**: Uses QuickBooks Desktop SDK (QBFC) to extract invoice data
- **Webhook Integration**: Sends invoice data via HTTP POST to configured endpoint
- **Configurable**: Settings managed through `appsettings.json`
- **Error Handling**: Comprehensive logging and retry mechanisms
- **Continuous Operation**: Polls QuickBooks periodically for new invoices

## Project Structure
```
QuickBooks Integration/
├── Models/                          # Data models
│   ├── Invoice.cs                   # Invoice data structure
│   └── QuickBooksETLConfiguration.cs # Configuration model
├── Services/                        # Business logic services
│   ├── IQuickBooksService.cs        # QuickBooks service interface
│   ├── QuickBooksService.cs         # QuickBooks Desktop integration
│   ├── IWebhookService.cs           # Webhook service interface
│   ├── WebhookService.cs            # HTTP webhook client
│   └── QuickBooksETLWorker.cs       # Main background service
├── Scripts/                         # PowerShell management scripts
│   ├── install-service.ps1          # Service installation
│   ├── uninstall-service.ps1        # Service uninstallation
│   ├── manage-service.ps1           # Service management
│   ├── test-service.ps1             # Service testing
│   └── build-and-deploy.ps1         # Build and deployment
├── Examples/                        # Sample data files
│   └── sample-invoice.json          # Sample invoice format
├── Configuration Files
│   ├── appsettings.json             # Production configuration
│   ├── appsettings.Development.json # Development configuration
│   └── QuickBooksETLService.csproj  # Project file
├── Setup and Testing Scripts
│   ├── setup.ps1                    # PowerShell setup script
│   ├── setup.bat                    # Command prompt setup script
│   ├── test-installation.ps1        # PowerShell test script
│   ├── test-installation.bat        # Command prompt test script
│   ├── run-dev.ps1                  # PowerShell development runner
│   └── run-dev.bat                  # Command prompt development runner
├── Core Files
│   ├── Program.cs                   # Application entry point
│   ├── Interop.QBFC15Lib.dll        # QuickBooks SDK library
│   └── .gitignore                   # Git ignore rules
└── Documentation
    ├── README.md                    # Comprehensive documentation
    ├── SETUP.md                     # Setup instructions
    └── PROJECT_SUMMARY.md           # This file
```

## Prerequisites
- Windows 10 or later
- .NET 9 Runtime
- QuickBooks Desktop (any supported version)
- Administrator privileges for service installation

## Quick Start Guide

### 1. Test the Installation
```powershell
# PowerShell
.\test-installation.ps1

# Command Prompt
test-installation.bat
```

### 2. Setup and Install
```powershell
# PowerShell (Recommended)
.\setup.ps1

# Command Prompt
setup.bat
```

### 3. Development Mode
```powershell
# PowerShell
.\run-dev.ps1

# Command Prompt
run-dev.bat
```

### 4. Service Management
```powershell
# Check status
.\Scripts\manage-service.ps1 -Action status

# Start service
.\Scripts\manage-service.ps1 -Action start

# Stop service
.\Scripts\manage-service.ps1 -Action stop

# View logs
.\Scripts\manage-service.ps1 -Action logs
```

## Configuration
The service is configured through `appsettings.json`:

```json
{
  "QuickBooksETL": {
    "WebhookUrl": "https://etl.saris.info.tz/api/webhook/ngorongoro-quickbook",
    "PollingIntervalMinutes": 5,
    "QuickBooksAppName": "QuickBooks ETL Service",
    "QuickBooksCompanyFile": "",
    "RetryAttempts": 3,
    "RetryDelaySeconds": 30,
    "LogLevel": "Information"
  }
}
```

## Key Changes Made
1. **DLL Reference**: Updated project file to reference local `Interop.QBFC15Lib.dll` instead of hardcoded path
2. **DLL Inclusion**: Added DLL to project content so it gets copied to output directory
3. **Git Ignore**: Created comprehensive `.gitignore` file for .NET projects
4. **Setup Scripts**: Created both PowerShell and batch file setup scripts
5. **Test Scripts**: Created installation verification scripts
6. **Development Tools**: Created development runner scripts
7. **Documentation**: Comprehensive README and setup instructions

## Build and Deploy
```bash
# Build
dotnet build -c Release

# Publish
dotnet publish -c Release -o ./publish

# Install service
.\Scripts\install-service.ps1
```

## Monitoring
- **Event Viewer**: Windows Logs > Application > QuickBooksETLService
- **Service Status**: `.\Scripts\manage-service.ps1 -Action status`
- **Logs**: `.\Scripts\manage-service.ps1 -Action logs`

## Troubleshooting
1. **Service won't start**: Check Event Viewer for errors
2. **QuickBooks connection fails**: Ensure QuickBooks Desktop is running
3. **Webhook calls fail**: Check network connectivity and URL
4. **No invoices processed**: Check polling interval and permissions

## Support
- Check Event Viewer logs
- Review README.md for detailed instructions
- Use test scripts to verify installation
- Check configuration settings

## License
This project is provided as-is for integration purposes. Please ensure compliance with QuickBooks Desktop SDK licensing requirements.
