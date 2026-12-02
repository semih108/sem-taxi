using Vorfahrt.Models;
using Vorfahrt.Services;

namespace Vorfahrt.Views;

public partial class DriverPage : ContentPage
{
    private readonly AppState _app;

    public DriverPage(AppState app)
    {
        InitializeComponent();
        _app = app;
        BindingContext = app;
    }

    private void OnAcceptClicked(object? sender, EventArgs e)
    {
        if ((sender as BindableObject)?.BindingContext is Job job) _app.Accept(job);
    }

    private void OnCompleteClicked(object? sender, EventArgs e)
    {
        if ((sender as BindableObject)?.BindingContext is Job job) _app.Complete(job);
    }

    private void OnRefreshClicked(object? sender, EventArgs e) => _app.RefreshJobs();
}
