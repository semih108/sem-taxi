import SwiftUI
import MapKit

struct TrackingView: View {
    let bookingID: UUID
    @EnvironmentObject var app: AppState
    @State private var camera: MapCameraPosition = .automatic

    var body: some View {
        if let booking = app.booking(id: bookingID) {
            ScrollView {
                VStack(spacing: 16) {
                    map(for: booking)
                        .frame(height: 280)
                        .clipShape(RoundedRectangle(cornerRadius: 18))

                    StatusCard(booking: booking)

                    if let driver = booking.driver {
                        DriverCard(driver: driver, service: booking.service)
                    }

                    DetailsCard(booking: booking, payment: app.paymentMethod)

                    if booking.status == .scheduled {
                        Button("Demo: Fahrt jetzt starten") { app.startSimulation(booking.id) }
                            .buttonStyle(.borderedProminent)
                    }

                    if booking.status.isActive {
                        Button("Buchung stornieren", role: .destructive) { app.cancel(booking.id) }
                            .buttonStyle(.bordered)
                    }
                }
                .padding()
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle(booking.service.title)
            .navigationBarTitleDisplayMode(.inline)
        } else {
            ContentUnavailableView("Fahrt nicht gefunden", systemImage: "questionmark.circle")
        }
    }

    private func map(for booking: Booking) -> some View {
        Map(position: $camera) {
            Marker(booking.service.pickupLabel, systemImage: "mappin", coordinate: booking.pickup.coordinate)
                .tint(.green)
            Marker(booking.service.destinationLabel, systemImage: "flag.checkered", coordinate: booking.destination.coordinate)
                .tint(.red)
            if let position = booking.driverCoordinate {
                Annotation("Fahrer", coordinate: position) {
                    Image(systemName: "car.fill")
                        .font(.caption)
                        .foregroundStyle(.white)
                        .padding(7)
                        .background(Circle().fill(booking.service.color))
                        .shadow(radius: 3)
                }
            }
        }
    }
}

private struct StatusCard: View {
    let booking: Booking

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if booking.status == .cancelled {
                Label("Storniert", systemImage: "xmark.circle.fill")
                    .foregroundStyle(.red)
                    .font(.headline)
            } else if booking.status == .scheduled, let date = booking.scheduledFor {
                Label("Geplant für \(date.formatted(date: .abbreviated, time: .shortened))", systemImage: "calendar")
                    .font(.headline)
            } else {
                ForEach(BookingStatus.flow, id: \.self) { step in
                    let done = booking.status.rawValue >= step.rawValue
                    let current = booking.status == step && step != .completed
                    HStack {
                        Image(systemName: done ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(done ? Color.green : Color.secondary)
                        Text(step.title(for: booking.service))
                            .fontWeight(current ? .semibold : .regular)
                            .foregroundStyle(done ? Color.primary : Color.secondary)
                        Spacer()
                        if current { ProgressView() }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }
}

private struct DriverCard: View {
    let driver: Driver
    let service: ServiceType

    private var note: String {
        switch service {
        case .heimbringen: return "Kommt mit E-Scooter und fährt dein Auto"
        case .werkstatt: return "Holt dein Auto ab und bringt es zur Werkstatt"
        case .kurier: return "Liefert mit eigenem PKW"
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(driver.initials)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(Circle().fill(service.color.gradient))
            VStack(alignment: .leading, spacing: 2) {
                Text(driver.name).font(.headline)
                Text("★ \(driver.rating, specifier: "%.1f") · \(driver.trips) Fahrten")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(note).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button { } label: { Image(systemName: "phone.fill") }
                .buttonStyle(.bordered)
            Button { } label: { Image(systemName: "message.fill") }
                .buttonStyle(.bordered)
        }
        .padding()
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }
}

private struct DetailsCard: View {
    let booking: Booking
    let payment: PaymentMethod

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Details").font(.headline)
            row(booking.service.pickupLabel, booking.pickup.name)
            row(booking.service.destinationLabel, booking.destination.name)
            ForEach(booking.details, id: \.self) { detail in
                let parts = detail.components(separatedBy: ": ")
                row(parts.first ?? "", parts.dropFirst().joined(separator: ": "))
            }
            if !booking.note.isEmpty { row("Anmerkung", booking.note) }
            Divider()
            row("Preis", booking.price.euro)
            row("Bezahlung", payment.rawValue)
        }
        .font(.subheadline)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(value).multilineTextAlignment(.trailing)
        }
    }
}
