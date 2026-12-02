using System.Collections.ObjectModel;
using Vorfahrt.Models;
using Vorfahrt.Services;

namespace Vorfahrt.ViewModels;

public sealed record StepItem(string Title, bool Done, bool Current)
{
    public string Icon => Done ? "✅" : "⚪";
    public FontAttributes Weight => Current ? FontAttributes.Bold : FontAttributes.None;
    public Color TextColor => Done ? Color.FromArgb("#111827") : Color.FromArgb("#9CA3AF");
}

public sealed record DetailRow(string Label, string Value);

public sealed class TrackingViewModel : ObservableBase
{
    public TrackingViewModel(Booking booking, AppState app)
    {
        Booking = booking;
        CancelCommand = new Command(() => app.Cancel(Booking));
        StartDemoCommand = new Command(() => app.StartDemo(Booking));

        var rows = new List<DetailRow>
        {
            new(booking.Service.PickupLabel, booking.Pickup.Name),
            new(booking.Service.DestinationLabel, booking.Destination.Name)
        };
        foreach (var detail in booking.Details)
        {
            var i = detail.IndexOf(": ", StringComparison.Ordinal);
            rows.Add(i > 0 ? new DetailRow(detail[..i], detail[(i + 2)..]) : new DetailRow("", detail));
        }
        if (booking.ScheduledFor is { } date) rows.Add(new DetailRow("Termin", Format.DateTimeText(date)));
        if (!string.IsNullOrWhiteSpace(booking.Note)) rows.Add(new DetailRow("Anmerkung", booking.Note));
        rows.Add(new DetailRow("Preis", booking.PriceText));
        rows.Add(new DetailRow("Bezahlung", app.PaymentMethod));
        Details = rows;

        RebuildSteps();
        Booking.PropertyChanged += (_, e) =>
        {
            if (e.PropertyName == nameof(Booking.Status)) RebuildSteps();
        };
    }

    public Booking Booking { get; }
    public ObservableCollection<StepItem> Steps { get; } = new();
    public IReadOnlyList<DetailRow> Details { get; }
    public Command CancelCommand { get; }
    public Command StartDemoCommand { get; }

    public string DriverNote => Booking.Service.Type switch
    {
        ServiceType.Heimbringen => "Kommt mit E-Scooter und fährt dein Auto",
        ServiceType.Werkstatt => "Holt dein Auto ab und bringt es zur Werkstatt",
        _ => "Liefert mit eigenem PKW"
    };

    private void RebuildSteps()
    {
        Steps.Clear();
        foreach (var step in StatusTexts.Flow)
        {
            var done = !Booking.IsCancelled && Booking.Status >= step;
            var current = Booking.Status == step && step != BookingStatus.Completed;
            Steps.Add(new StepItem(StatusTexts.For(step, Booking.Service.Type), done, current));
        }
    }
}
