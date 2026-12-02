namespace Vorfahrt;

public partial class App : Application
{
    private readonly AppShell _shell;

    public App(AppShell shell)
    {
        InitializeComponent();
        UserAppTheme = AppTheme.Light; // Prototyp: nur helles Design
        _shell = shell;
    }

    protected override Window CreateWindow(IActivationState? activationState)
    {
        var window = new Window(_shell) { Title = "Vorfahrt" };
#if WINDOWS
        // Unter Windows wie ein Handy-Bildschirm anzeigen
        window.Width = 430;
        window.Height = 860;
#endif
        return window;
    }
}
