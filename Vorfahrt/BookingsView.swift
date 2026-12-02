import SwiftUI

struct BookingsView: View {
    @EnvironmentObject var app: AppState

    private var active: [Booking] { app.bookings.filter { $0.status.isActive } }
    private var past: [Booking] { app.bookings.filter { !$0.status.isActive } }

    var body: some View {
        NavigationStack {
            Group {
                if app.bookings.isEmpty {
                    ContentUnavailableView("Noch keine Fahrten",
                                           systemImage: "car",
                                           description: Text("Deine Buchungen erscheinen hier."))
                } else {
                    List {
                        if !active.isEmpty {
                            Section("Aktiv") {
                                ForEach(active) { booking in
                                    NavigationLink(value: booking.id) { BookingRow(booking: booking) }
                                }
                            }
                        }
                        if !past.isEmpty {
                            Section("Vergangen") {
                                ForEach(past) { booking in
                                    NavigationLink(value: booking.id) { BookingRow(booking: booking) }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Meine Fahrten")
            .navigationDestination(for: UUID.self) { TrackingView(bookingID: $0) }
        }
    }
}

struct BookingRow: View {
    let booking: Booking

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: booking.service.icon)
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(booking.service.color, in: RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 2) {
                Text("\(booking.pickup.name) → \(booking.destination.name)")
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                Text(booking.status.title(for: booking.service))
                    .font(.caption)
                    .foregroundStyle(booking.status == .cancelled ? Color.red : Color.secondary)
                Text((booking.scheduledFor ?? booking.createdAt).formatted(date: .abbreviated, time: .shortened))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            Spacer()
            Text(booking.price.euro).font(.subheadline)
        }
    }
}
