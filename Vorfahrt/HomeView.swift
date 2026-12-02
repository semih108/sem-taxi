import SwiftUI

struct HomeView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        NavigationStack(path: $app.homePath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Hallo, \(app.userName.components(separatedBy: " ").first ?? "")!")
                            .font(.title2.bold())
                        Text("Was dürfen wir heute für dich erledigen?")
                            .foregroundStyle(.secondary)
                    }
                    .padding(.bottom, 4)

                    if let active = app.activeBooking {
                        NavigationLink(value: active.id) {
                            ActiveBookingBanner(booking: active)
                        }
                        .buttonStyle(.plain)
                    }

                    ForEach(ServiceType.allCases) { service in
                        NavigationLink(value: service) {
                            ServiceCard(service: service)
                        }
                        .buttonStyle(.plain)
                    }

                    HowItWorks()
                }
                .padding()
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Vorfahrt")
            .navigationDestination(for: ServiceType.self) { BookingFormView(service: $0) }
            .navigationDestination(for: UUID.self) { TrackingView(bookingID: $0) }
        }
    }
}

struct ServiceCard: View {
    let service: ServiceType

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: service.icon)
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(service.color.gradient, in: RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 4) {
                Text(service.title).font(.headline)
                Text(service.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                Text("ab \(service.basePrice.euro)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(service.color)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").foregroundStyle(.tertiary)
        }
        .padding()
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }
}

struct ActiveBookingBanner: View {
    let booking: Booking

    var body: some View {
        HStack(spacing: 12) {
            if booking.status == .scheduled {
                Image(systemName: "calendar").foregroundStyle(booking.service.color)
            } else {
                ProgressView()
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(booking.service.title).font(.caption).foregroundStyle(.secondary)
                Text(booking.status.title(for: booking.service)).font(.headline)
            }
            Spacer()
            Text("Details").font(.subheadline)
            Image(systemName: "chevron.right").font(.caption)
        }
        .padding()
        .background(booking.service.color.opacity(0.15), in: RoundedRectangle(cornerRadius: 18))
    }
}

private struct HowItWorks: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("So funktioniert's").font(.headline)
            Label("Dienst wählen und Route angeben", systemImage: "1.circle.fill")
            Label("Fixpreis sehen und buchen", systemImage: "2.circle.fill")
            Label("Fahrer live auf der Karte verfolgen", systemImage: "3.circle.fill")
        }
        .font(.subheadline)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }
}
