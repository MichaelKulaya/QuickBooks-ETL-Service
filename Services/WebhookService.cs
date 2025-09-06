using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using QuickBooksETLService.Models;
using System.Text;
using System.Text.Json;

namespace QuickBooksETLService.Services;

public class WebhookService : IWebhookService
{
    private readonly HttpClient _httpClient;
    private readonly ILogger<WebhookService> _logger;
    private readonly QuickBooksETLConfiguration _config;

    public WebhookService(HttpClient httpClient, ILogger<WebhookService> logger, IOptions<QuickBooksETLConfiguration> config)
    {
        _httpClient = httpClient;
        _logger = logger;
        _config = config.Value;
    }

    public async Task<bool> SendInvoiceAsync(Invoice invoice)
    {
        return await SendWithRetry(async () =>
        {
            var json = JsonSerializer.Serialize(invoice, new JsonSerializerOptions
            {
                PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
                WriteIndented = true
            });

            var content = new StringContent(json, Encoding.UTF8, "application/json");

            _logger.LogDebug("Sending invoice {InvoiceNumber} to webhook", invoice.InvoiceNumber);

            var response = await _httpClient.PostAsync(_config.WebhookUrl, content);
            
            if (response.IsSuccessStatusCode)
            {
                _logger.LogInformation("Successfully sent invoice {InvoiceNumber} to webhook", invoice.InvoiceNumber);
                return true;
            }
            else
            {
                var responseContent = await response.Content.ReadAsStringAsync();
                _logger.LogError("Failed to send invoice {InvoiceNumber} to webhook. Status: {StatusCode}, Response: {Response}", 
                    invoice.InvoiceNumber, response.StatusCode, responseContent);
                return false;
            }
        });
    }

    public async Task<bool> SendInvoicesAsync(List<Invoice> invoices)
    {
        if (!invoices.Any())
        {
            _logger.LogInformation("No invoices to send");
            return true;
        }

        _logger.LogInformation("Sending {Count} invoices to webhook", invoices.Count);

        var successCount = 0;
        var tasks = invoices.Select(async invoice =>
        {
            var success = await SendInvoiceAsync(invoice);
            if (success) Interlocked.Increment(ref successCount);
            return success;
        });

        var results = await Task.WhenAll(tasks);
        var allSuccessful = results.All(r => r);

        _logger.LogInformation("Sent {SuccessCount}/{TotalCount} invoices successfully", successCount, invoices.Count);

        return allSuccessful;
    }

    private async Task<bool> SendWithRetry(Func<Task<bool>> operation)
    {
        for (int attempt = 1; attempt <= _config.RetryAttempts; attempt++)
        {
            try
            {
                var result = await operation();
                if (result) return true;

                if (attempt < _config.RetryAttempts)
                {
                    _logger.LogWarning("Attempt {Attempt} failed, retrying in {DelaySeconds} seconds...", 
                        attempt, _config.RetryDelaySeconds);
                    await Task.Delay(TimeSpan.FromSeconds(_config.RetryDelaySeconds));
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Attempt {Attempt} failed with exception: {Message}", attempt, ex.Message);
                
                if (attempt < _config.RetryAttempts)
                {
                    await Task.Delay(TimeSpan.FromSeconds(_config.RetryDelaySeconds));
                }
            }
        }

        _logger.LogError("All {RetryAttempts} attempts failed", _config.RetryAttempts);
        return false;
    }
}
