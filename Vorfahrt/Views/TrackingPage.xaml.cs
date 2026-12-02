using Vorfahrt.ViewModels;

namespace Vorfahrt.Views;

public partial class TrackingPage : ContentPage
{
    public TrackingPage(TrackingViewModel viewModel)
    {
        InitializeComponent();
        BindingContext = viewModel;
    }

    private async void OnContactClicked(object? sender, EventArgs e)
    {
        await DisplayAlertAsync("Prototyp", "Anrufen und Chatten kommen in der nächsten Version.", "OK");
    }
}
