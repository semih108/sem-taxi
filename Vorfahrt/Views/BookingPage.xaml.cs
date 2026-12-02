using Vorfahrt.Models;
using Vorfahrt.Services;
using Vorfahrt.ViewModels;

namespace Vorfahrt.Views;

public partial class BookingPage : ContentPage
{
    private readonly AppState _app;

    public BookingPage(BookingViewModel viewModel, AppState app)
    {
        InitializeComponent();
        _app = app;
        BindingContext = viewModel;
        viewModel.Booked += OnBooked;
    }

    private async void OnBooked(Booking booking)
    {
        // Formular durch die Tracking-Ansicht ersetzen
        await Navigation.PushAsync(new TrackingPage(new TrackingViewModel(booking, _app)));
        Navigation.RemovePage(this);
    }
}
