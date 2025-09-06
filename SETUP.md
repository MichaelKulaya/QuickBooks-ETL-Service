# QuickBooks ETL Service Setup Guide

## Prerequisites

### 1. Install .NET 9 Runtime
- Download from: https://dotnet.microsoft.com/download/dotnet/9.0
- Install the .NET 9 Runtime for Windows

### 2. Install QuickBooks Desktop SDK

The QuickBooks Desktop SDK (QBFC15Lib) must be installed manually:

1. **Download QBFC15Lib**:
   - Visit: https://developer.intuit.com/app/developer/qbdesktop/docs/get-started/get-started-with-quickbooks-desktop-sdk
   - Download the QuickBooks Desktop SDK
   - Extract the files

2. **Install QBFC15Lib**:
   - Run the QBFC15Lib installer as Administrator
   - Follow the installation wizard
   - The SDK will be installed to: `C:\Program Files (x86)\Intuit\IDN\QBFC15Lib\`

3. **Add Reference to Project**:
   - Open the project in Visual Studio or your preferred IDE
   - Right-click on the project → Add → Reference
   - Browse to: `C:\Program Files (x86)\Intuit\IDN\QBFC15Lib\QBFC15Lib.dll`
   - Add the reference

   **OR** manually edit the `.csproj` file:
   ```xml
   <ItemGroup>
     <Reference Include="QBFC15Lib">
       <HintPath>C:\Program Files (x86)\Intuit\IDN\QBFC15Lib\QBFC15Lib.dll</HintPath>
     </Reference>
   </ItemGroup>
   ```

### 3. QuickBooks Desktop Setup

1. **Install QuickBooks Desktop**:
   - Install any supported version of QuickBooks Desktop
   - Ensure it's properly licensed and activated

2. **Configure Company File**:
   - Open QuickBooks Desktop
   - Open your company file
   - Note the file path for configuration

3. **Enable SDK Access**:
   - In QuickBooks Desktop, go to Edit → Preferences
   - Navigate to Integrated Applications
   - Click "Integrated Applications" tab
   - Ensure "Don't show any warnings" is selected for this application

## Building the Service

### Method 1: Using Visual Studio

1. Open `QuickBooksETLService.csproj` in Visual Studio
2. Build → Build Solution (Ctrl+Shift+B)
3. Build → Publish Solution (for deployment)

### Method 2: Using Command Line

1. **Navigate to project directory**:
   ```cmd
   cd "D:\Projects\QuickBooks Integration"
   ```

2. **Restore packages**:
   ```cmd
   dotnet restore
   ```

3. **Build the project**:
   ```cmd
   dotnet build -c Release
   ```

4. **Publish the service**:
   ```cmd
   dotnet publish -c Release -o ./publish
   ```

## Configuration

### 1. Update appsettings.json

Edit the configuration file with your specific settings:

```json
{
  "QuickBooksETL": {
    "WebhookUrl": "https://etl.saris.info.tz/api/webhook/ngorongoro-quickbook",
    "PollingIntervalMinutes": 5,
    "QuickBooksAppName": "QuickBooks ETL Service",
    "QuickBooksCompanyFile": "C:\\Path\\To\\Your\\CompanyFile.QBW",
    "RetryAttempts": 3,
    "RetryDelaySeconds": 30,
    "LogLevel": "Information"
  }
}
```

### 2. Test Configuration

Before installing as a service, test the configuration:

1. **Run in console mode**:
   ```cmd
   dotnet run --configuration Release
   ```

2. **Check logs** for any connection issues
3. **Verify webhook endpoint** is accessible

## Installation

### 1. Install as Windows Service

**Using PowerShell (Recommended)**:
```powershell
# Run as Administrator
.\Scripts\install-service.ps1
```

**Using sc.exe**:
```cmd
# Run as Administrator
sc.exe create "QuickBooksETLService" binPath="C:\Path\To\Your\QuickBooksETLService.exe" start=auto DisplayName="QuickBooks ETL Service"
```

### 2. Start the Service

```powershell
# Using PowerShell script
.\Scripts\manage-service.ps1 -Action start

# Using sc.exe
sc.exe start "QuickBooksETLService"

# Using Services console
services.msc
```

## Verification

### 1. Check Service Status

```powershell
.\Scripts\manage-service.ps1 -Action status
```

### 2. View Logs

```powershell
# View recent logs
.\Scripts\manage-service.ps1 -Action logs

# Or check Event Viewer
eventvwr.msc
```

### 3. Test Invoice Processing

1. Create a test invoice in QuickBooks Desktop
2. Wait for the polling interval
3. Check logs for processing confirmation
4. Verify webhook endpoint receives the data

## Troubleshooting

### Common Issues

1. **"QBFC15Lib not found" error**:
   - Ensure QBFC15Lib is properly installed
   - Check the reference path in the project
   - Rebuild the project

2. **QuickBooks connection fails**:
   - Ensure QuickBooks Desktop is running
   - Check company file path in configuration
   - Verify QuickBooks SDK permissions

3. **Service won't start**:
   - Check Event Viewer for detailed error messages
   - Ensure .NET 9 Runtime is installed
   - Verify all dependencies are available

4. **Webhook calls fail**:
   - Test webhook endpoint manually
   - Check network connectivity
   - Verify SSL certificates

### Debug Mode

Enable debug logging for troubleshooting:

```json
{
  "Logging": {
    "LogLevel": {
      "Default": "Debug"
    }
  },
  "QuickBooksETL": {
    "LogLevel": "Debug",
    "PollingIntervalMinutes": 1
  }
}
```

## Security Notes

- The service runs with Local System privileges
- Ensure webhook endpoints use HTTPS
- Consider implementing webhook authentication
- Regularly update dependencies
- Monitor service logs for security issues

## Support

For additional support:

1. Check the main README.md file
2. Review Event Viewer logs
3. Test individual components (QuickBooks connection, webhook calls)
4. Verify all prerequisites are met
