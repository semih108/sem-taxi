using System.Collections.ObjectModel;
using System.ComponentModel;
using Vorfahrt.Models;

namespace Vorfahrt.Services;

/// Zentraler App-Zustand. Im Prototyp läuft alles lokal und simuliert;
/// später ersetzt ein Backend (z. B. ASP.NET Core + SignalR) diese Logik.
public sealed class AppState : ObservableBase
{
    public AppState()
    {
        foreach (var booking in MockData.PastBookings()) Track(booking);
        foreach (var job in MockData.Jobs()) OpenJobs.Add(job);
    }

    public IReadOnlyList<ServiceInfo> Services => ServiceInfo.All;
    public IReadOnlyList<string> PaymentMethods { get; } = ["Apple Pay", "Kreditkarte", "Rechnung"];

    // ---------- Profil ----------

    private string _userName = "Max Mustermann";
    public string UserName
    {
        get => _userName;
        set { if (Set(ref _userName, value)) Notify(nameof(Greeting)); }
    }

    public string Greeting =>
        $"Hallo, {(UserName ?? "").Split(' ', StringSplitOptions.RemoveEmptyEntries).FirstOrDefault() ?? ""}!";

    private string _defaultPlate = "FK-123AB";
    public string DefaultPlate { get => _defaultPlate; set => Set(ref _defaultPlate, value); }

    private string _paymentMethod = "Apple Pay";
    public string PaymentMethod { get => _paymentMethod; set => Set(ref _paymentMethod, value ?? "Apple Pay"); }

    // ---------- Kunde ----------

    public ObservableCollection<Booking> Bookings { get; } = new();

    public Booking? ActiveBooking => Bookings.FirstOrDefault(b => b.IsActive);
    public bool HasActiveBooking => ActiveBooking is not null;

    public Booking Book(ServiceInfo service, Place pickup, Place destination, DateTime? scheduledFor,
                        IReadOnlyList<string> details, string note, double price)
    {
        var booking = new Booking
        {
            Service = service, Pickup = pickup, Destination = destination,
            ScheduledFor = scheduledFor, Details = details, Note = note, Price = price,
            Status = scheduledFor is null ? BookingStatus.Searching : BookingStatus.Scheduled
        };
        Track(booking, insertAtTop: true);
        if (scheduledFor is null) _ = SimulateAsync(booking);
        return booking;
    }

    public void Cancel(Booking booking) => booking.Status = BookingStatus.Cancelled;

    public void StartDemo(Booking booking) => _ = SimulateAsync(booking);

    /// Spielt den Ablauf einer Fahrt in ca. 15 Sekunden durch.
    private static async Task SimulateAsync(Booking b)
    {
        b.Status = BookingStatus.Searching;
        b.Progress = 0;

        await Task.Delay(2000);
        if (!b.IsActive) return;
        b.Driver = MockData.Drivers[Random.Shared.Next(MockData.Drivers.Count)];
        b.Status = BookingStatus.DriverAssigned;

        await Task.Delay(2000);
        if (!b.IsActive) return;
        b.Status = BookingStatus.EnRoute;
        for (var i = 1; i <= 10; i++)
        {
            await Task.Delay(500);
            if (!b.IsActive) return;
            b.Progress = i / 20.0;
        }

        b.Status = BookingStatus.InProgress;
        for (var i = 11; i <= 20; i++)
        {
            await Task.Delay(500);
            if (!b.IsActive) return;
            b.Progress = i / 20.0;
        }

        b.Status = BookingStatus.Completed;
    }

    private void Track(Booking booking, bool insertAtTop = false)
    {
        booking.PropertyChanged += OnBookingChanged;
        if (insertAtTop) Bookings.Insert(0, booking); else Bookings.Add(booking);
        Notify(nameof(ActiveBooking), nameof(HasActiveBooking));
    }

    private void OnBookingChanged(object? sender, PropertyChangedEventArgs e)
    {
        if (e.PropertyName == nameof(Booking.Status))
            Notify(nameof(ActiveBooking), nameof(HasActiveBooking));
    }

    // ---------- Fahrer ----------

    public ObservableCollection<Job> OpenJobs { get; } = new();
    public ObservableCollection<Job> AcceptedJobs { get; } = new();
    public bool HasAcceptedJobs => AcceptedJobs.Count > 0;

    private bool _isDriverOnline;
    public bool IsDriverOnline
    {
        get => _isDriverOnline;
        set { if (Set(ref _isDriverOnline, value)) Notify(nameof(IsDriverOffline), nameof(OnlineText)); }
    }
    public bool IsDriverOffline => !IsDriverOnline;
    public string OnlineText => IsDriverOnline ? "🟢 Online – du bekommst Aufträge" : "⚫ Offline";

    private double _earningsToday;
    public double EarningsToday
    {
        get => _earningsToday;
        set { if (Set(ref _earningsToday, value)) Notify(nameof(EarningsText)); }
    }
    public string EarningsText => Format.Euro(EarningsToday);

    private int _jobsDoneToday;
    public int JobsDoneToday { get => _jobsDoneToday; set => Set(ref _jobsDoneToday, value); }

    public void Accept(Job job)
    {
        OpenJobs.Remove(job);
        AcceptedJobs.Add(job);
        Notify(nameof(HasAcceptedJobs));
    }

    public void Complete(Job job)
    {
        AcceptedJobs.Remove(job);
        EarningsToday += job.Payout;
        JobsDoneToday++;
        Notify(nameof(HasAcceptedJobs));
    }

    public void RefreshJobs()
    {
        OpenJobs.Clear();
        foreach (var job in MockData.Jobs()) OpenJobs.Add(job);
    }
}
