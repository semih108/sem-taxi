using Vorfahrt.Models;
using Vorfahrt.Services;

namespace Vorfahrt.ViewModels;

public sealed class BookingViewModel : ObservableBase
{
    private static readonly Dictionary<string, double> ParcelMultipliers = new()
    {
        ["Klein (Rucksack)"] = 1.0,
        ["Mittel (Kofferraum)"] = 1.3,
        ["Groß (Rückbank umgeklappt)"] = 1.8
    };

    private readonly AppState _app;

    public BookingViewModel(ServiceInfo service, AppState app)
    {
        Service = service;
        _app = app;
        _pickup = MockData.Places[1];
        _destination = MockData.Places[3];
        _workshop = MockData.Workshops[0];
        _plate = app.DefaultPlate;
        _time = TimeSpan.FromHours(Math.Min(23, DateTime.Now.Hour + 1));
        BookCommand = new Command(Book, () => IsValid);
    }

    public event Action<Booking>? Booked;

    public ServiceInfo Service { get; }
    public Command BookCommand { get; }

    public IReadOnlyList<Place> Places => MockData.Places;
    public IReadOnlyList<Place> Workshops => MockData.Workshops;
    public IReadOnlyList<string> WorkshopServices => MockData.WorkshopServices;
    public IReadOnlyList<string> Transmissions { get; } = ["Schaltung", "Automatik"];
    public IReadOnlyList<string> ParcelSizes { get; } = ParcelMultipliers.Keys.ToList();

    public bool IsHeimbringen => Service.Type == ServiceType.Heimbringen;
    public bool IsWerkstatt => Service.Type == ServiceType.Werkstatt;
    public bool IsNotWerkstatt => !IsWerkstatt;
    public bool IsKurier => Service.Type == ServiceType.Kurier;
    public DateTime MinDate => DateTime.Today;

    // ---------- Route ----------

    private Place _pickup;
    public Place Pickup
    {
        get => _pickup;
        set { if (value is not null && Set(ref _pickup, value)) Recalc(); }
    }

    private Place _destination;
    public Place Destination
    {
        get => _destination;
        set { if (value is not null && Set(ref _destination, value)) Recalc(); }
    }

    private Place _workshop;
    public Place Workshop
    {
        get => _workshop;
        set { if (value is not null && Set(ref _workshop, value)) Recalc(); }
    }

    public Place Target => IsWerkstatt ? Workshop : Destination;

    // ---------- Zeitpunkt ----------

    private bool _scheduleLater;
    public bool ScheduleLater
    {
        get => _scheduleLater;
        set { if (Set(ref _scheduleLater, value)) Notify(nameof(BookButtonText)); }
    }

    private DateTime _date = DateTime.Today;
    public DateTime Date { get => _date; set => Set(ref _date, value); }

    private TimeSpan _time;
    public TimeSpan Time { get => _time; set => Set(ref _time, value); }

    // ---------- Dienst-spezifisch ----------

    private string _plate;
    public string Plate
    {
        get => _plate;
        set { if (Set(ref _plate, value ?? "")) Recalc(); }
    }

    private string _transmission = "Schaltung";
    public string Transmission { get => _transmission; set => Set(ref _transmission, value ?? "Schaltung"); }

    private string _workshopService = MockData.WorkshopServices[0];
    public string WorkshopService { get => _workshopService; set => Set(ref _workshopService, value ?? MockData.WorkshopServices[0]); }

    private bool _keyHandover = true;
    public bool KeyHandover { get => _keyHandover; set => Set(ref _keyHandover, value); }

    private string _parcelSize = "Mittel (Kofferraum)";
    public string ParcelSize
    {
        get => _parcelSize;
        set { if (value is not null && Set(ref _parcelSize, value)) Recalc(); }
    }

    private string _itemDescription = "";
    public string ItemDescription
    {
        get => _itemDescription;
        set { if (Set(ref _itemDescription, value ?? "")) Recalc(); }
    }

    private string _note = "";
    public string Note { get => _note; set => Set(ref _note, value ?? ""); }

    // ---------- Preis und Prüfung ----------

    public double Price => PriceCalculator.Estimate(Service, Pickup, Target,
        IsKurier ? ParcelMultipliers.GetValueOrDefault(ParcelSize, 1.3) : 1.0);

    public string PriceText => Format.Euro(Price);
    public string DistanceText => $"ca. {Pickup.DistanceKm(Target):0} km · Bezahlung per {_app.PaymentMethod}";

    public string? ValidationMessage => Pickup == Target ? "Start und Ziel dürfen nicht gleich sein." : null;
    public bool HasValidationMessage => ValidationMessage is not null;

    public bool IsValid =>
        Pickup != Target &&
        (!IsHeimbringen || !string.IsNullOrWhiteSpace(Plate)) &&
        (!IsKurier || !string.IsNullOrWhiteSpace(ItemDescription));

    public string BookButtonText => ScheduleLater ? "Termin buchen" : "Jetzt buchen";

    private void Recalc()
    {
        Notify(nameof(Target), nameof(Price), nameof(PriceText), nameof(DistanceText),
               nameof(ValidationMessage), nameof(HasValidationMessage), nameof(IsValid));
        BookCommand.ChangeCanExecute();
    }

    private void Book()
    {
        List<string> details = Service.Type switch
        {
            ServiceType.Heimbringen => [$"Fahrzeug: {Plate.Trim().ToUpperInvariant()}", $"Getriebe: {Transmission}"],
            ServiceType.Werkstatt => [$"Leistung: {WorkshopService}",
                                      KeyHandover ? "Schlüssel: persönliche Übergabe" : "Schlüssel: Schlüsselbox"],
            _ => [$"Größe: {ParcelSize}", $"Inhalt: {ItemDescription.Trim()}"]
        };

        DateTime? scheduled = ScheduleLater ? Date.Date + Time : null;
        var booking = _app.Book(Service, Pickup, Target, scheduled, details, Note.Trim(), Price);
        Booked?.Invoke(booking);
    }
}
