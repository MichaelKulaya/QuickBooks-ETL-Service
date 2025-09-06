namespace QuickBooksETLService.Models;

public class QuickBooksETLConfiguration
{
    public string WebhookUrl { get; set; } = string.Empty;
    public int PollingIntervalMinutes { get; set; } = 5;
    public string QuickBooksAppName { get; set; } = "QuickBooks ETL Service";
    public string QuickBooksCompanyFile { get; set; } = string.Empty;
    public int RetryAttempts { get; set; } = 3;
    public int RetryDelaySeconds { get; set; } = 30;
    public string LogLevel { get; set; } = "Information";
}
