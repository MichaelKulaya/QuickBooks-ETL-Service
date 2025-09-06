using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Logging.EventLog;
using QuickBooksETLService.Services;
using QuickBooksETLService.Models;

namespace QuickBooksETLService;

public class Program
{
    public static void Main(string[] args)
    {
        var builder = Host.CreateApplicationBuilder(args);
        
        // Configure Windows Service
        builder.Services.AddWindowsService(options =>
        {
            options.ServiceName = "QuickBooksETLService";
        });

        // Configure logging
        builder.Logging.AddEventLog(new EventLogSettings
        {
            SourceName = "QuickBooksETLService",
            LogName = "Application"
        });

        // Add configuration
        builder.Services.Configure<QuickBooksETLConfiguration>(
            builder.Configuration.GetSection("QuickBooksETL"));

        // Register services
        builder.Services.AddSingleton<IQuickBooksService, QuickBooksService>();
        builder.Services.AddSingleton<IWebhookService, WebhookService>();
        builder.Services.AddHttpClient<IWebhookService, WebhookService>();
        builder.Services.AddHostedService<QuickBooksETLWorker>();

        var host = builder.Build();
        host.Run();
    }
}
