using Vorfahrt.Models;
using Vorfahrt.Services;
using Vorfahrt.ViewModels;

namespace Vorfahrt.Views;

public partial class BookingsPage : ContentPage
{
    private readonly AppState _app;

    public BookingsPage(AppState app)
    {
        InitializeComponent();
        _app = app;
        BindingContext = app;
    }

    private async void OnSelectionChanged(object? sender, SelectionChangedEventArgs e)
    {
        if (e.CurrentSelection.FirstOrDefault() is not Booking booking) return;
        if (sender is CollectionView list) list.SelectedItem = null;
        await Navigation.PushAsync(new TrackingPage(new TrackingViewModel(booking, _app)));
    }
}
