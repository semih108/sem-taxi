using Vorfahrt.Services;

namespace Vorfahrt.Views;

public partial class ProfilePage : ContentPage
{
    public ProfilePage(AppState app)
    {
        InitializeComponent();
        BindingContext = app;
    }
}
