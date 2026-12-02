import SwiftUI

/// Zentraler App-Zustand. Im Prototyp läuft alles lokal und simuliert;
/// später ersetzt ein Backend (z. B. Firebase/Supabase) diese Logik.
@MainActor
final class AppState: ObservableObject {
    // Kunde
    @Published var userName = "Max Mustermann"
    @Published var defaultPlate = "FK-123AB"
    @Published var paymentMethod = PaymentMethod.applePay
    @Published var bookings: [Booking] = MockData.pastBookings
    @Published var homePath = NavigationPath()

    // Fahrer
    @Published var isDriverOnline = false
    @Published var driverServices: Set<ServiceType> = Set(ServiceType.allCases)
    @Published var openJobs: [Job] = MockData.jobs
    @Published var acceptedJobs: [Job] = []
    @Published var earningsToday: Double = 0
    @Published var jobsDoneToday = 0

    var activeBooking: Booking? { bookings.first { $0.status.isActive } }

    func booking(id: UUID) -> Booking? { bookings.first { $0.id == id } }

    // MARK: Kunde

    @discardableResult
    func book(service: ServiceType, pickup: Place, destination: Place,
              scheduledFor: Date?, details: [String], note: String, price: Double) -> UUID {
        let booking = Booking(service: service, pickup: pickup, destination: destination,
                              scheduledFor: scheduledFor, details: details, note: note,
                              price: price, status: scheduledFor == nil ? .searching : .scheduled)
        bookings.insert(booking, at: 0)
        if scheduledFor == nil { startSimulation(booking.id) }
        return booking.id
    }

    func cancel(_ id: UUID) {
        update(id) { $0.status = .cancelled }
    }

    /// Spielt den Ablauf einer Fahrt in ca. 15 Sekunden durch.
    func startSimulation(_ id: UUID) {
        update(id) { $0.status = .searching }
        Task {
            try? await Task.sleep(for: .seconds(2))
            guard isRunning(id) else { return }
            update(id) {
                $0.status = .driverAssigned
                $0.driver = MockData.drivers.randomElement()
            }

            try? await Task.sleep(for: .seconds(2))
            guard isRunning(id) else { return }
            update(id) { $0.status = .enRoute; $0.progress = 0 }
            for step in 1...10 {
                try? await Task.sleep(for: .milliseconds(500))
                guard isRunning(id) else { return }
                update(id) { $0.progress = Double(step) / 10 }
            }

            update(id) { $0.status = .inProgress; $0.progress = 0 }
            for step in 1...10 {
                try? await Task.sleep(for: .milliseconds(500))
                guard isRunning(id) else { return }
                update(id) { $0.progress = Double(step) / 10 }
            }

            update(id) { $0.status = .completed }
        }
    }

    // MARK: Fahrer

    func accept(_ job: Job) {
        openJobs.removeAll { $0.id == job.id }
        acceptedJobs.append(job)
    }

    func complete(_ job: Job) {
        acceptedJobs.removeAll { $0.id == job.id }
        earningsToday += job.payout
        jobsDoneToday += 1
    }

    func refreshJobs() {
        openJobs = MockData.jobs
    }

    // MARK: Helfer

    private func isRunning(_ id: UUID) -> Bool {
        booking(id: id)?.status.isActive == true
    }

    private func update(_ id: UUID, _ change: (inout Booking) -> Void) {
        guard let index = bookings.firstIndex(where: { $0.id == id }) else { return }
        change(&bookings[index])
    }
}
