using System.ComponentModel;
using System.Globalization;
using System.Runtime.CompilerServices;
using Microsoft.Maui.Graphics;

namespace Vorfahrt.Models;

// ---------- Basis für Datenbindung ----------

public abstract class ObservableBase : INotifyPropertyChanged
{
    public event PropertyChangedEventHandler? PropertyChanged;

    protected void OnPropertyChanged([CallerMemberName] string? name = null) =>
        PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(name));

    protected bool Set<T>(ref T field, T value, [CallerMemberName] string? name = null)
    {
        if (EqualityComparer<T>.Default.Equals(field, value)) return false;
        field = value;
        OnPropertyChanged(name);
        return true;
    }

    protected void Notify(params string[] names)
    {
        foreach (var n in names) OnPropertyChanged(n);
    }
}

public static class Format
{
    private static readonly CultureInfo At = CultureInfo.GetCultureInfo("de-AT");
    public static string Euro(double value) => value.ToString("C", At);
    public static string DateTimeText(DateTime d) => d.ToString("ddd, d. MMM, HH:mm", At);
}

// ---------- Dienste ----------

public enum ServiceType { Heimbringen, Werkstatt, Kurier }

public sealed class ServiceInfo
{
    public required ServiceType Type { get; init; }
    public required string Title { get; init; }
    public required string Subtitle { get; init; }
    public required string Emoji { get; init; }
    public required Color Color { get; init; }
    public required double BasePrice { get; init; }
    public required double PricePerKm { get; init; }
    public required string PickupLabel { get; init; }
    public required string DestinationLabel { get; init; }

    public string FromPriceText => $"ab {Format.Euro(BasePrice)}";

    public static IReadOnlyList<ServiceInfo> All { get; } =
    [
        new ServiceInfo
        {
            Type = ServiceType.Heimbringen,
            Title = "Heimbringdienst",
            Subtitle = "Wir fahren dich in deinem eigenen Auto sicher heim.",
            Emoji = "🌙",
            Color = Color.FromArgb("#4F46E5"),
            BasePrice = 15, PricePerKm = 1.9,
            PickupLabel = "Abholort", DestinationLabel = "Zuhause"
        },
        new ServiceInfo
        {
            Type = ServiceType.Werkstatt,
            Title = "Werkstatt-Service",
            Subtitle = "Wir bringen dein Auto zur Werkstatt – du sparst dir den Weg.",
            Emoji = "🔧",
            Color = Color.FromArgb("#F59E0B"),
            BasePrice = 25, PricePerKm = 1.5,
            PickupLabel = "Abholort", DestinationLabel = "Werkstatt"
        },
        new ServiceInfo
        {
            Type = ServiceType.Kurier,
            Title = "Kurier",
            Subtitle = "Pakete, Einkäufe und Möbel – schnell geliefert.",
            Emoji = "📦",
            Color = Color.FromArgb("#14B8A6"),
            BasePrice = 8, PricePerKm = 1.2,
            PickupLabel = "Abholung", DestinationLabel = "Zustellung"
        }
    ];
}

// ---------- Orte ----------

public sealed record Place(string Name, double Lat, double Lon)
{
    /// Luftlinie × 1,3 als grobe Schätzung der Straßenkilometer
    public double DistanceKm(Place other)
    {
        const double earthRadiusKm = 6371;
        double ToRad(double deg) => deg * Math.PI / 180;
        var dLat = ToRad(other.Lat - Lat);
        var dLon = ToRad(other.Lon - Lon);
        var a = Math.Sin(dLat / 2) * Math.Sin(dLat / 2) +
                Math.Cos(ToRad(Lat)) * Math.Cos(ToRad(other.Lat)) *
                Math.Sin(dLon / 2) * Math.Sin(dLon / 2);
        return earthRadiusKm * 2 * Math.Atan2(Math.Sqrt(a), Math.Sqrt(1 - a)) * 1.3;
    }

    public override string ToString() => Name;
}

// ---------- Status ----------

public enum BookingStatus { Scheduled, Searching, DriverAssigned, EnRoute, InProgress, Completed, Cancelled }

public static class StatusTexts
{
    public static readonly BookingStatus[] Flow =
    [
        BookingStatus.Searching, BookingStatus.DriverAssigned, BookingStatus.EnRoute,
        BookingStatus.InProgress, BookingStatus.Completed
    ];

    public static string For(BookingStatus status, ServiceType service) => status switch
    {
        BookingStatus.Scheduled => "Geplant",
        BookingStatus.Searching => "Suche Fahrer …",
        BookingStatus.DriverAssigned => "Fahrer gefunden",
        BookingStatus.EnRoute => service == ServiceType.Kurier ? "Fahrer fährt zur Abholung" : "Fahrer ist unterwegs zu dir",
        BookingStatus.InProgress => service switch
        {
            ServiceType.Heimbringen => "Unterwegs nach Hause",
            ServiceType.Werkstatt => "Auto auf dem Weg zur Werkstatt",
            _ => "Lieferung unterwegs"
        },
        BookingStatus.Completed => service switch
        {
            ServiceType.Heimbringen => "Sicher angekommen",
            ServiceType.Werkstatt => "In der Werkstatt abgegeben",
            _ => "Zugestellt"
        },
        _ => "Storniert"
    };
}

// ---------- Fahrer ----------

public sealed class Driver
{
    public required string Name { get; init; }
    public required double Rating { get; init; }
    public required int Trips { get; init; }

    public string Initials => string.Concat(Name.Split(' ', StringSplitOptions.RemoveEmptyEntries).Select(p => p[0]));
    public string RatingText => $"★ {Rating:0.0} · {Trips} Fahrten";
}

// ---------- Buchung ----------

public sealed class Booking : ObservableBase
{
    public Guid Id { get; } = Guid.NewGuid();
    public required ServiceInfo Service { get; init; }
    public required Place Pickup { get; init; }
    public required Place Destination { get; init; }
    public DateTime? ScheduledFor { get; init; }
    public IReadOnlyList<string> Details { get; init; } = [];
    public string Note { get; init; } = "";
    public double Price { get; init; }
    public DateTime CreatedAt { get; init; } = DateTime.Now;

    private BookingStatus _status;
    public BookingStatus Status
    {
        get => _status;
        set
        {
            if (Set(ref _status, value))
                Notify(nameof(StatusText), nameof(IsActive), nameof(IsBusy), nameof(IsScheduled),
                       nameof(IsCancelled), nameof(ShowSteps), nameof(CanStartDemo), nameof(StatusColor));
        }
    }

    private Driver? _driver;
    public Driver? Driver
    {
        get => _driver;
        set { if (Set(ref _driver, value)) Notify(nameof(HasDriver)); }
    }

    private double _progress;
    /// Fortschritt der ganzen Fahrt (0 = Fahrer startet, 1 = angekommen)
    public double Progress
    {
        get => _progress;
        set => Set(ref _progress, value);
    }

    public string StatusText => StatusTexts.For(Status, Service.Type);
    public bool IsActive => Status is not (BookingStatus.Completed or BookingStatus.Cancelled);
    public bool IsBusy => Status is BookingStatus.Searching or BookingStatus.DriverAssigned
                                   or BookingStatus.EnRoute or BookingStatus.InProgress;
    public bool IsScheduled => Status == BookingStatus.Scheduled;
    public bool IsCancelled => Status == BookingStatus.Cancelled;
    public bool ShowSteps => !IsScheduled && !IsCancelled;
    public bool CanStartDemo => IsScheduled;
    public bool HasDriver => Driver is not null;
    public Color StatusColor => IsCancelled ? Colors.Red : Color.FromArgb("#6B7280");

    public string RouteText => $"{Pickup.Name} → {Destination.Name}";
    public string PriceText => Format.Euro(Price);
    public string DateText => Format.DateTimeText(ScheduledFor ?? CreatedAt);
    public string ScheduledText => ScheduledFor is { } d ? $"📅 Geplant für {Format.DateTimeText(d)}" : "";
}

// ---------- Fahrer-Aufträge ----------

public sealed class Job
{
    public Guid Id { get; } = Guid.NewGuid();
    public required ServiceInfo Service { get; init; }
    public required Place From { get; init; }
    public required Place To { get; init; }
    public required double Payout { get; init; }
    public required string When { get; init; }

    public string RouteText => $"{From.Name} → {To.Name}";
    public string InfoText => $"{Service.Title} · {When} · ca. {From.DistanceKm(To):0} km";
    public string PayoutText => Format.Euro(Payout);
}

// ---------- Preis ----------

public static class PriceCalculator
{
    public static double Estimate(ServiceInfo service, Place from, Place to, double multiplier = 1.0)
    {
        var price = (service.BasePrice + from.DistanceKm(to) * service.PricePerKm) * multiplier;
        return Math.Round(price * 2, MidpointRounding.AwayFromZero) / 2; // auf 50 Cent runden
    }
}
