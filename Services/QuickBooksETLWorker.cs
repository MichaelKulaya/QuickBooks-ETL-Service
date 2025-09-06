using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using QuickBooksETLService.Models;

namespace QuickBooksETLService.Services;

public class QuickBooksETLWorker : BackgroundService
{
    private readonly ILogger<QuickBooksETLWorker> _logger;
    private readonly IQuickBooksService _quickBooksService;
    private readonly IWebhookService _webhookService;
    private readonly QuickBooksETLConfiguration _config;
    private DateTime _lastProcessedDate = DateTime.Now.AddDays(-1);

    public QuickBooksETLWorker(
        ILogger<QuickBooksETLWorker> logger,
        IQuickBooksService quickBooksService,
        IWebhookService webhookService,
        IOptions<QuickBooksETLConfiguration> config)
    {
        _logger = logger;
        _quickBooksService = quickBooksService;
        _webhookService = webhookService;
        _config = config.Value;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        _logger.LogInformation("QuickBooks ETL Worker started at: {Time}", DateTimeOffset.Now);

        // Initial connection to QuickBooks
        if (!await _quickBooksService.ConnectAsync())
        {
            _logger.LogError("Failed to connect to QuickBooks Desktop. Service will retry periodically.");
        }

        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                await ProcessInvoicesAsync();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error occurred during invoice processing: {Message}", ex.Message);
            }

            var delay = TimeSpan.FromMinutes(_config.PollingIntervalMinutes);
            _logger.LogDebug("Waiting {Minutes} minutes before next processing cycle", delay.TotalMinutes);
            
            await Task.Delay(delay, stoppingToken);
        }

        _logger.LogInformation("QuickBooks ETL Worker stopped at: {Time}", DateTimeOffset.Now);
    }

    private async Task ProcessInvoicesAsync()
    {
        try
        {
            // Ensure we're connected to QuickBooks
            if (!_quickBooksService.IsConnected)
            {
                _logger.LogInformation("Attempting to reconnect to QuickBooks Desktop...");
                if (!await _quickBooksService.ConnectAsync())
                {
                    _logger.LogWarning("Failed to reconnect to QuickBooks Desktop. Skipping this cycle.");
                    return;
                }
            }

            _logger.LogInformation("Processing invoices since {LastProcessedDate}", _lastProcessedDate);

            // Get invoices from QuickBooks
            var invoices = await _quickBooksService.GetInvoicesAsync(_lastProcessedDate);

            if (invoices.Any())
            {
                _logger.LogInformation("Found {Count} new invoices to process", invoices.Count);

                // Send invoices to webhook
                var success = await _webhookService.SendInvoicesAsync(invoices);

                if (success)
                {
                    _lastProcessedDate = DateTime.Now;
                    _logger.LogInformation("Successfully processed {Count} invoices", invoices.Count);
                }
                else
                {
                    _logger.LogError("Failed to send some or all invoices to webhook");
                }
            }
            else
            {
                _logger.LogDebug("No new invoices found");
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error processing invoices: {Message}", ex.Message);
        }
    }

    public override async Task StopAsync(CancellationToken cancellationToken)
    {
        _logger.LogInformation("QuickBooks ETL Worker is stopping...");
        
        await _quickBooksService.DisconnectAsync();
        
        await base.StopAsync(cancellationToken);
    }
}
