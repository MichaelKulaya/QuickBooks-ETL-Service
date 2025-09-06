# QuickBooks ETL Service

A Windows Service built with .NET 9 that integrates QuickBooks Desktop with an ETL webhook API. The service continuously monitors QuickBooks Desktop for new invoices and sends them to a configured webhook endpoint.

## Features

- **Windows Service**: Runs as a background service on Windows 10
- **QuickBooks Desktop Integration**: Uses QuickBooks Desktop SDK (QBFC) to extract invoice data
- **Webhook Integration**: Sends invoice data via HTTP POST to configured endpoint
- **Configurable**: Settings managed through `appsettings.json`
- **Error Handling**: Comprehensive logging and retry mechanisms
- **Continuous Operation**: Polls QuickBooks periodically for new invoices

## Prerequisites

- Windows 10 or later
- .NET 9 Runtime
- QuickBooks Desktop (any supported version)
- Administrator privileges for service installation

## Project Structure

```
QuickBooksETLService/
├── Models/
│   ├── Invoice.cs                    # Invoice data models
│   └── QuickBooksETLConfiguration.cs # Configuration model
├── Services/
│   ├── IQuickBooksService.cs         # QuickBooks service interface
│   ├── QuickBooksService.cs          # QuickBooks Desktop integration
│   ├── IWebhookService.cs            # Webhook service interface
│   ├── WebhookService.cs             # HTTP webhook client
│   └── QuickBooksETLWorker.cs        # Main background service
├── Scripts/
│   ├── install-service.ps1           # Service installation script
│   ├── uninstall-service.ps1         # Service uninstallation script
│   └── manage-service.ps1            # Service management script
├── appsettings.json                  # Configuration file
├── appsettings.Development.json      # Development configuration
├── Program.cs                        # Application entry point
└── QuickBooksETLService.csproj      # Project file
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

### Configuration Options

- **WebhookUrl**: The endpoint URL for sending invoice data
- **PollingIntervalMinutes**: How often to check for new invoices (1-60 minutes)
- **QuickBooksAppName**: Application name shown in QuickBooks
- **QuickBooksCompanyFile**: Path to QuickBooks company file (optional)
- **RetryAttempts**: Number of retry attempts for failed webhook calls
- **RetryDelaySeconds**: Delay between retry attempts
- **LogLevel**: Logging level (Debug, Information, Warning, Error)

## Invoice Data Format

The service sends invoice data in the following JSON format:

```json
{
  "invoiceNumber": "INV-001",
  "date": "2024-01-15T10:30:00Z",
  "customer": {
    "id": "CUST-123",
    "name": "Acme Corporation",
    "email": "contact@acme.com",
    "phone": "+1-555-0123"
  },
  "amount": 1500.00,
  "lineItems": [
    {
      "description": "Professional Services",
      "quantity": 10.0,
      "unitPrice": 100.00,
      "amount": 1000.00,
      "itemRef": "SERV-001"
    },
    {
      "description": "Consulting",
      "quantity": 5.0,
      "unitPrice": 100.00,
      "amount": 500.00,
      "itemRef": "CONS-001"
    }
  ],
  "memo": "Monthly services",
  "terms": "Net 30",
  "dueDate": "2024-02-14T00:00:00Z",
  "status": "Pending"
}
```

## Building the Project

1. **Install .NET 9 SDK**:
   ```bash
   # Download and install from: https://dotnet.microsoft.com/download/dotnet/9.0
   ```

2. **Build the project**:
   ```bash
   dotnet build -c Release
   ```

3. **Publish the service**:
   ```bash
   dotnet publish -c Release -o ./publish
   ```

## Installation

### Method 1: Using PowerShell Scripts (Recommended)

1. **Open PowerShell as Administrator**

2. **Install the service**:
   ```powershell
   .\Scripts\install-service.ps1
   ```

3. **Start the service**:
   ```powershell
   .\Scripts\manage-service.ps1 -Action start
   ```

### Method 2: Using sc.exe

1. **Build and publish the project** (see Building section)

2. **Install the service**:
   ```cmd
   sc.exe create "QuickBooksETLService" binPath="C:\Path\To\Your\QuickBooksETLService.exe" start=auto DisplayName="QuickBooks ETL Service"
   ```

3. **Start the service**:
   ```cmd
   sc.exe start "QuickBooksETLService"
   ```

## Service Management

### Using PowerShell Scripts

```powershell
# Check service status
.\Scripts\manage-service.ps1 -Action status

# Start the service
.\Scripts\manage-service.ps1 -Action start

# Stop the service
.\Scripts\manage-service.ps1 -Action stop

# Restart the service
.\Scripts\manage-service.ps1 -Action restart

# View recent logs
.\Scripts\manage-service.ps1 -Action logs
```

### Using sc.exe

```cmd
# Check service status
sc.exe query "QuickBooksETLService"

# Start the service
sc.exe start "QuickBooksETLService"

# Stop the service
sc.exe stop "QuickBooksETLService"

# Delete the service
sc.exe delete "QuickBooksETLService"
```

### Using Services Console

1. Open **Services** (services.msc)
2. Find **QuickBooks ETL Service**
3. Right-click for context menu options

## Monitoring and Logging

### Event Viewer

The service logs to the Windows Event Viewer:

1. Open **Event Viewer** (eventvwr.msc)
2. Navigate to **Windows Logs > Application**
3. Filter by source: **QuickBooksETLService**

### Log Levels

- **Debug**: Detailed information for troubleshooting
- **Information**: General service operations
- **Warning**: Non-critical issues
- **Error**: Critical errors and failures

## Troubleshooting

### Common Issues

1. **Service won't start**:
   - Check Event Viewer for error details
   - Ensure .NET 9 Runtime is installed
   - Verify QuickBooks Desktop is running
   - Check configuration file syntax

2. **QuickBooks connection fails**:
   - Ensure QuickBooks Desktop is running
   - Check if company file is accessible
   - Verify QuickBooks SDK is properly installed

3. **Webhook calls fail**:
   - Check network connectivity
   - Verify webhook URL is correct
   - Check webhook endpoint is accessible
   - Review retry settings in configuration

4. **No invoices are processed**:
   - Check polling interval setting
   - Verify invoice date filters
   - Check QuickBooks permissions
   - Review service logs for errors

### Debug Mode

To run in debug mode for troubleshooting:

1. **Update appsettings.json**:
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

2. **Restart the service**:
   ```powershell
   .\Scripts\manage-service.ps1 -Action restart
   ```

## Uninstallation

### Using PowerShell Script

```powershell
.\Scripts\uninstall-service.ps1
```

### Using sc.exe

```cmd
sc.exe stop "QuickBooksETLService"
sc.exe delete "QuickBooksETLService"
```

## Security Considerations

- The service runs with Local System privileges
- Ensure webhook endpoints use HTTPS
- Consider implementing authentication for webhook calls
- Regularly review service logs for security issues
- Keep .NET Runtime and dependencies updated

## Support

For issues and questions:

1. Check the Event Viewer logs
2. Review this documentation
3. Verify configuration settings
4. Test QuickBooks Desktop connectivity
5. Test webhook endpoint accessibility

## License

This project is provided as-is for integration purposes. Please ensure compliance with QuickBooks Desktop SDK licensing requirements.
