using Vorfahrt.Services;
using Vorfahrt.Views;

namespace Vorfahrt;

public static class MauiProgram
{
    public static MauiApp CreateMauiApp()
    {
        var builder = MauiApp.CreateBuilder();
        builder.UseMauiApp<App>();

        // Zentraler Zustand (im Prototyp alles lokal und simuliert)
        builder.Services.AddSingleton<AppState>();

        builder.Services.AddSingleton<AppShell>();
        builder.Services.AddSingleton<HomePage>();
        builder.Services.AddSingleton<BookingsPage>();
        builder.Services.AddSingleton<DriverPage>();
        builder.Services.AddSingleton<ProfilePage>();

        return builder.Build();
    }
}
