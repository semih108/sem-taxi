import SwiftUI
import CoreLocation

// MARK: - Dienste

enum ServiceType: String, CaseIterable, Identifiable, Hashable {
    case heimbringen, werkstatt, kurier

    var id: String { rawValue }

    var title: String {
        switch self {
        case .heimbringen: return "Heimbringdienst"
        case .werkstatt: return "Werkstatt-Service"
        case .kurier: return "Kurier"
        }
    }

    var subtitle: String {
        switch self {
        case .heimbringen: return "Wir fahren dich in deinem eigenen Auto sicher heim."
        case .werkstatt: return "Wir bringen dein Auto zur Werkstatt – du sparst dir den Weg."
        case .kurier: return "Pakete, Einkäufe und Möbel – schnell geliefert."
        }
    }

    var icon: String {
        switch self {
        case .heimbringen: return "moon.stars.fill"
        case .werkstatt: return "wrench.and.screwdriver.fill"
        case .kurier: return "shippingbox.fill"
        }
    }

    var color: Color {
        switch self {
        case .heimbringen: return .indigo
        case .werkstatt: return .orange
        case .kurier: return .teal
        }
    }

    var basePrice: Double {
        switch self {
        case .heimbringen: return 15
        case .werkstatt: return 25
        case .kurier: return 8
        }
    }

    var pricePerKm: Double {
        switch self {
        case .heimbringen: return 1.9
        case .werkstatt: return 1.5
        case .kurier: return 1.2
        }
    }

    var pickupLabel: String { self == .kurier ? "Abholung" : "Abholort" }
    var destinationLabel: String {
        switch self {
        case .heimbringen: return "Zuhause"
        case .werkstatt: return "Werkstatt"
        case .kurier: return "Zustellung"
        }
    }
}

// MARK: - Orte

struct Place: Identifiable, Hashable {
    let name: String
    let latitude: Double
    let longitude: Double

    var id: String { name }
    var coordinate: CLLocationCoordinate2D { .init(latitude: latitude, longitude: longitude) }

    /// Luftlinie × 1,3 als grobe Schätzung der Straßenkilometer
    func distanceKm(to other: Place) -> Double {
        let a = CLLocation(latitude: latitude, longitude: longitude)
        let b = CLLocation(latitude: other.latitude, longitude: other.longitude)
        return a.distance(from: b) / 1000 * 1.3
    }
}

// MARK: - Optionen

enum Transmission: String, CaseIterable, Identifiable {
    case manual = "Schaltung", automatic = "Automatik"
    var id: String { rawValue }
}

enum ParcelSize: String, CaseIterable, Identifiable {
    case small = "Klein (Rucksack)"
    case medium = "Mittel (Kofferraum)"
    case large = "Groß (Rückbank umgeklappt)"
    var id: String { rawValue }
    var multiplier: Double {
        switch self {
        case .small: return 1.0
        case .medium: return 1.3
        case .large: return 1.8
        }
    }
}

enum PaymentMethod: String, CaseIterable, Identifiable {
    case applePay = "Apple Pay", card = "Kreditkarte", invoice = "Rechnung"
    var id: String { rawValue }
}

// MARK: - Buchung

enum BookingStatus: Int, CaseIterable, Hashable {
    case scheduled, searching, driverAssigned, enRoute, inProgress, completed, cancelled

    static let flow: [BookingStatus] = [.searching, .driverAssigned, .enRoute, .inProgress, .completed]

    var isActive: Bool { self != .completed && self != .cancelled }

    func title(for service: ServiceType) -> String {
        switch self {
        case .scheduled: return "Geplant"
        case .searching: return "Suche Fahrer …"
        case .driverAssigned: return "Fahrer gefunden"
        case .enRoute: return service == .kurier ? "Fahrer fährt zur Abholung" : "Fahrer ist unterwegs zu dir"
        case .inProgress:
            switch service {
            case .heimbringen: return "Unterwegs nach Hause"
            case .werkstatt: return "Auto auf dem Weg zur Werkstatt"
            case .kurier: return "Lieferung unterwegs"
            }
        case .completed:
            switch service {
            case .heimbringen: return "Sicher angekommen"
            case .werkstatt: return "In der Werkstatt abgegeben"
            case .kurier: return "Zugestellt"
            }
        case .cancelled: return "Storniert"
        }
    }
}

struct Driver: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let rating: Double
    let trips: Int

    var initials: String {
        name.split(separator: " ").compactMap { $0.first }.map(String.init).joined()
    }
}

struct Booking: Identifiable {
    let id = UUID()
    let service: ServiceType
    let pickup: Place
    let destination: Place
    var scheduledFor: Date?
    var details: [String]
    var note: String
    var price: Double
    var status: BookingStatus
    var driver: Driver?
    var progress: Double = 0
    var createdAt: Date = .now

    var distanceKm: Double { pickup.distanceKm(to: destination) }

    private var driverStart: CLLocationCoordinate2D {
        .init(latitude: pickup.latitude + 0.025, longitude: pickup.longitude - 0.02)
    }

    /// Simulierte Position des Fahrers für die Karte
    var driverCoordinate: CLLocationCoordinate2D? {
        switch status {
        case .driverAssigned: return driverStart
        case .enRoute: return Self.interpolate(driverStart, pickup.coordinate, progress)
        case .inProgress: return Self.interpolate(pickup.coordinate, destination.coordinate, progress)
        default: return nil
        }
    }

    private static func interpolate(_ a: CLLocationCoordinate2D, _ b: CLLocationCoordinate2D, _ t: Double) -> CLLocationCoordinate2D {
        .init(latitude: a.latitude + (b.latitude - a.latitude) * t,
              longitude: a.longitude + (b.longitude - a.longitude) * t)
    }
}

// MARK: - Fahrer-Aufträge

struct Job: Identifiable {
    let id = UUID()
    let service: ServiceType
    let from: Place
    let to: Place
    let payout: Double
    let whenText: String

    var distanceKm: Double { from.distanceKm(to: to) }
}

// MARK: - Preis

enum PriceCalculator {
    static func estimate(service: ServiceType, from: Place, to: Place, parcelSize: ParcelSize = .medium) -> Double {
        var price = service.basePrice + from.distanceKm(to: to) * service.pricePerKm
        if service == .kurier { price *= parcelSize.multiplier }
        return (price * 2).rounded() / 2 // auf 50 Cent runden
    }
}

extension Double {
    var euro: String {
        formatted(.currency(code: "EUR").locale(Locale(identifier: "de_AT")))
    }
}
