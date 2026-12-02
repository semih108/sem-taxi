namespace Vorfahrt.Models;

/// Beispieldaten für den Prototyp – keine echten Adressen oder Betriebe.
public static class MockData
{
    public static IReadOnlyList<Place> Places { get; } =
    [
        new("Dornbirn Bahnhof", 47.4137, 9.7377),
        new("Bregenz Festspielhaus", 47.5045, 9.7392),
        new("Feldkirch Zentrum", 47.2378, 9.5981),
        new("Koblach", 47.3306, 9.5956),
        new("Götzis", 47.3342, 9.6417),
        new("Hohenems", 47.3633, 9.6894),
        new("Lustenau", 47.4269, 9.6578),
        new("Bludenz", 47.1547, 9.8222)
    ];

    public static IReadOnlyList<Place> Workshops { get; } =
    [
        new("Musterwerkstatt Götzis", 47.3398, 9.6352),
        new("Demo-Autohaus Dornbirn", 47.4021, 9.7290),
        new("Beispiel-Garage Bludenz", 47.1601, 9.8105)
    ];

    public static IReadOnlyList<string> WorkshopServices { get; } =
    [
        "Service / Inspektion",
        "Pickerl (§57a)",
        "Reifenwechsel",
        "Reparatur nach Absprache"
    ];

    public static IReadOnlyList<Driver> Drivers { get; } =
    [
        new Driver { Name = "Lukas Meier", Rating = 4.9, Trips = 212 },
        new Driver { Name = "Anna Berger", Rating = 4.8, Trips = 158 },
        new Driver { Name = "Jonas Keller", Rating = 5.0, Trips = 87 }
    ];

    private static ServiceInfo S(ServiceType t) => ServiceInfo.All.First(s => s.Type == t);

    public static IEnumerable<Booking> PastBookings() =>
    [
        new Booking
        {
            Service = S(ServiceType.Heimbringen),
            Pickup = Places[1], Destination = Places[3],
            Details = ["Fahrzeug: FK-482LM", "Getriebe: Schaltung"],
            Price = 64.5, Status = BookingStatus.Completed, Driver = Drivers[0], Progress = 1,
            CreatedAt = DateTime.Now.AddDays(-3)
        },
        new Booking
        {
            Service = S(ServiceType.Kurier),
            Pickup = Places[0], Destination = Places[4],
            Details = ["Größe: Mittel (Kofferraum)", "Inhalt: Umzugskartons"],
            Price = 29.0, Status = BookingStatus.Completed, Driver = Drivers[1], Progress = 1,
            CreatedAt = DateTime.Now.AddDays(-9)
        }
    ];

    public static IEnumerable<Job> Jobs() =>
    [
        new Job { Service = S(ServiceType.Heimbringen), From = Places[0], To = Places[5], Payout = 31.0, When = "Jetzt" },
        new Job { Service = S(ServiceType.Kurier), From = Places[6], To = Places[1], Payout = 18.5, When = "In 20 Min." },
        new Job { Service = S(ServiceType.Werkstatt), From = Places[3], To = Workshops[0], Payout = 24.0, When = "Morgen, 7:30" },
        new Job { Service = S(ServiceType.Kurier), From = Places[2], To = Places[7], Payout = 27.0, When = "Heute, 16:00" }
    ];
}
