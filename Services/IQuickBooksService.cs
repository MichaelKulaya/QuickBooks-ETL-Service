using QuickBooksETLService.Models;

namespace QuickBooksETLService.Services;

public interface IQuickBooksService
{
    Task<bool> ConnectAsync();
    Task DisconnectAsync();
    Task<List<Invoice>> GetInvoicesAsync(DateTime? fromDate = null);
    bool IsConnected { get; }
}
