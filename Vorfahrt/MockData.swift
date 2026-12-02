import Foundation

/// Beispieldaten für den Prototyp – keine echten Adressen oder Betriebe.
enum MockData {
    static let places: [Place] = [
        Place(name: "Dornbirn Bahnhof", latitude: 47.4137, longitude: 9.7377),
        Place(name: "Bregenz Festspielhaus", latitude: 47.5045, longitude: 9.7392),
        Place(name: "Feldkirch Zentrum", latitude: 47.2378, longitude: 9.5981),
        Place(name: "Koblach", latitude: 47.3306, longitude: 9.5956),
        Place(name: "Götzis", latitude: 47.3342, longitude: 9.6417),
        Place(name: "Hohenems", latitude: 47.3633, longitude: 9.6894),
        Place(name: "Lustenau", latitude: 47.4269, longitude: 9.6578),
        Place(name: "Bludenz", latitude: 47.1547, longitude: 9.8222)
    ]

    static let workshops: [Place] = [
        Place(name: "Musterwerkstatt Götzis", latitude: 47.3398, longitude: 9.6352),
        Place(name: "Demo-Autohaus Dornbirn", latitude: 47.4021, longitude: 9.7290),
        Place(name: "Beispiel-Garage Bludenz", latitude: 47.1601, longitude: 9.8105)
    ]

    static let workshopServices = [
        "Service / Inspektion",
        "Pickerl (§57a)",
        "Reifenwechsel",
        "Reparatur nach Absprache"
    ]

    static let drivers: [Driver] = [
        Driver(name: "Lukas Meier", rating: 4.9, trips: 212),
        Driver(name: "Anna Berger", rating: 4.8, trips: 158),
        Driver(name: "Jonas Keller", rating: 5.0, trips: 87)
    ]

    static var pastBookings: [Booking] {
        [
            Booking(service: .heimbringen,
                    pickup: places[1], destination: places[3],
                    details: ["Fahrzeug: FK-482LM", "Getriebe: Schaltung"],
                    note: "", price: 64.5, status: .completed,
                    driver: drivers[0], progress: 1,
                    createdAt: .now.addingTimeInterval(-86_400 * 3)),
            Booking(service: .kurier,
                    pickup: places[0], destination: places[4],
                    details: ["Größe: Mittel (Kofferraum)", "Inhalt: Umzugskartons"],
                    note: "", price: 29.0, status: .completed,
                    driver: drivers[1], progress: 1,
                    createdAt: .now.addingTimeInterval(-86_400 * 9))
        ]
    }

    static var jobs: [Job] {
        [
            Job(service: .heimbringen, from: places[0], to: places[5], payout: 31.0, whenText: "Jetzt"),
            Job(service: .kurier, from: places[6], to: places[1], payout: 18.5, whenText: "In 20 Min."),
            Job(service: .werkstatt, from: places[3], to: workshops[0], payout: 24.0, whenText: "Morgen, 7:30"),
            Job(service: .kurier, from: places[2], to: places[7], payout: 27.0, whenText: "Heute, 16:00")
        ]
    }
}
