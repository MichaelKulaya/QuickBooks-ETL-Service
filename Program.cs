using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using QuickBooksETLService.Models;
using QBFC15Lib;

namespace QuickBooksETLService.Services;

public class QuickBooksService : IQuickBooksService, IDisposable
{
    private readonly ILogger<QuickBooksService> _logger;
    private readonly QuickBooksETLConfiguration _config;
    private QBSessionManager? _sessionManager;
    private bool _isConnected = false;

    public bool IsConnected => _isConnected;

    public QuickBooksService(ILogger<QuickBooksService> logger, IOptions<QuickBooksETLConfiguration> config)
    {
        _logger = logger;
        _config = config.Value;
    }

    public async Task<bool> ConnectAsync()
    {
        try
        {
            _logger.LogInformation("Attempting to connect to QuickBooks Desktop...");

            _sessionManager = new QBSessionManager();
            
            // Open connection to QuickBooks
            _sessionManager.OpenConnection2("", _config.QuickBooksAppName, ENConnectionType.ctLocalQBD);
            
            // Begin session
            _sessionManager.BeginSession(_config.QuickBooksCompanyFile, ENOpenMode.omDontCare);

            _isConnected = true;
            _logger.LogInformation("Successfully connected to QuickBooks Desktop");
            return true;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to connect to QuickBooks Desktop: {Message}", ex.Message);
            _isConnected = false;
            return false;
        }
    }

    public async Task DisconnectAsync()
    {
        try
        {
            if (_sessionManager != null)
            {
                _sessionManager.EndSession();
                _sessionManager.CloseConnection();
                _sessionManager = null;
            }
            _isConnected = false;
            _logger.LogInformation("Disconnected from QuickBooks Desktop");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error disconnecting from QuickBooks Desktop: {Message}", ex.Message);
        }
    }

    public async Task<List<Invoice>> GetInvoicesAsync(DateTime? fromDate = null)
    {
        var invoices = new List<Invoice>();

        if (!_isConnected || _sessionManager == null)
        {
            _logger.LogWarning("Not connected to QuickBooks Desktop");
            return invoices;
        }

        try
        {
            _logger.LogInformation("Retrieving invoices from QuickBooks Desktop...");

            var requestSet = _sessionManager.CreateMsgSetRequest("US", 15, 0);
            requestSet.Attributes.OnError = ENRqOnError.roeContinue;

            var invoiceQuery = requestSet.AppendInvoiceQueryRq();
            
            // Set date filter if provided
            // TODO: Fix date filter properties - they don't exist in the current SDK version
            // if (fromDate.HasValue)
            // {
            //     invoiceQuery.ORInvoiceQuery.InvoiceFilter.ORDateRangeFilter.TxnDateRangeFilter.FromTxnDate.SetValue(fromDate.Value);
            //     invoiceQuery.ORInvoiceQuery.InvoiceFilter.ORDateRangeFilter.TxnDateRangeFilter.ToTxnDate.SetValue(DateTime.Now);
            // }

            // Include line items
            invoiceQuery.IncludeLineItems.SetValue(true);

            var responseSet = _sessionManager.DoRequests(requestSet);
            var response = responseSet.ResponseList.GetAt(0);

            if (response.StatusCode == 0)
            {
                var invoiceList = response.Detail as IInvoiceRetList;
                if (invoiceList != null)
                {
                    for (int i = 0; i < invoiceList.Count; i++)
                    {
                        var invoiceRet = invoiceList.GetAt(i);
                        var invoice = MapInvoiceFromQuickBooks(invoiceRet);
                        invoices.Add(invoice);
                    }
                }
            }
            else
            {
                _logger.LogError("QuickBooks query failed: {StatusMessage}", response.StatusMessage);
            }

            _logger.LogInformation("Retrieved {Count} invoices from QuickBooks Desktop", invoices.Count);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error retrieving invoices from QuickBooks Desktop: {Message}", ex.Message);
        }

        return invoices;
    }

    private Invoice MapInvoiceFromQuickBooks(IInvoiceRet invoiceRet)
    {
        var invoice = new Invoice
        {
            InvoiceNumber = invoiceRet.RefNumber?.GetValue() ?? string.Empty,
            Date = invoiceRet.TxnDate?.GetValue() ?? DateTime.MinValue,
            // TODO: Fix invoice amount property - TotalAmount and Amount don't exist in current SDK
            // Amount = (decimal)(invoiceRet.TotalAmount?.GetValue() ?? 0),
            Amount = 0, // Temporary fix
            Memo = invoiceRet.Memo?.GetValue(),
            Terms = invoiceRet.TermsRef?.FullName?.GetValue(),
            DueDate = invoiceRet.DueDate?.GetValue(),
            Status = invoiceRet.IsPending?.GetValue() == true ? "Pending" : "Paid"
        };

        // Map customer information
        if (invoiceRet.CustomerRef?.FullName != null)
        {
            invoice.Customer = new Customer
            {
                Id = invoiceRet.CustomerRef.ListID?.GetValue() ?? string.Empty,
                Name = invoiceRet.CustomerRef.FullName.GetValue() ?? string.Empty
            };
        }

        // Map line items
        if (invoiceRet.ORInvoiceLineRetList != null)
        {
            for (int i = 0; i < invoiceRet.ORInvoiceLineRetList.Count; i++)
            {
                var lineRet = invoiceRet.ORInvoiceLineRetList.GetAt(i);
                if (lineRet.InvoiceLineRet != null)
                {
                    var lineItem = new LineItem
                    {
                        Description = lineRet.InvoiceLineRet.Desc?.GetValue() ?? string.Empty,
                        Quantity = (decimal)(lineRet.InvoiceLineRet.Quantity?.GetValue() ?? 0),
                        UnitPrice = (decimal)(lineRet.InvoiceLineRet.Amount?.GetValue() ?? 0),
                        Amount = (decimal)(lineRet.InvoiceLineRet.Amount?.GetValue() ?? 0),
                        ItemRef = lineRet.InvoiceLineRet.ItemRef?.FullName?.GetValue()
                    };
                    invoice.LineItems.Add(lineItem);
                }
            }
        }

        return invoice;
    }

    public void Dispose()
    {
        DisconnectAsync().Wait();
        _sessionManager?.CloseConnection();
    }
}
