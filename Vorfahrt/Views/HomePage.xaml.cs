using Vorfahrt.Models;
using Vorfahrt.Services;
using Vorfahrt.ViewModels;

namespace Vorfahrt.Views;

public partial class HomePage : ContentPage
{
    private readonly AppState _app;

    public HomePage(AppState app)
    {
        InitializeComponent();
        _app = app;
        BindingContext = app;
    }

    private async void OnServiceTapped(object? sender, TappedEventArgs e)
    {
        if ((sender as BindableObject)?.BindingContext is ServiceInfo service)
            await Navigation.PushAsync(new BookingPage(new BookingViewModel(service, _app), _app));
    }

    private async void OnActiveBookingTapped(object? sender, TappedEventArgs e)
    {
        if (_app.ActiveBooking is { } booking)
            await Navigation.PushAsync(new TrackingPage(new TrackingViewModel(booking, _app)));
    }
}
