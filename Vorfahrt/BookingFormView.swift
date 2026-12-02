import SwiftUI

struct BookingFormView: View {
    let service: ServiceType
    @EnvironmentObject var app: AppState

    @State private var pickup = MockData.places[1]
    @State private var destination = MockData.places[3]
    @State private var workshop = MockData.workshops[0]
    @State private var scheduleLater = false
    @State private var date = Date().addingTimeInterval(3600)
    @State private var note = ""

    // Heimbringdienst
    @State private var plate = ""
    @State private var transmission = Transmission.manual

    // Werkstatt
    @State private var workshopService = MockData.workshopServices[0]
    @State private var keyHandover = true

    // Kurier
    @State private var parcelSize = ParcelSize.medium
    @State private var itemDescription = ""

    private var target: Place { service == .werkstatt ? workshop : destination }

    private var price: Double {
        PriceCalculator.estimate(service: service, from: pickup, to: target, parcelSize: parcelSize)
    }

    private var isValid: Bool {
        guard pickup != target else { return false }
        switch service {
        case .heimbringen: return !plate.trimmingCharacters(in: .whitespaces).isEmpty
        case .werkstatt: return true
        case .kurier: return !itemDescription.trimmingCharacters(in: .whitespaces).isEmpty
        }
    }

    var body: some View {
        Form {
            Section {
                HStack(spacing: 12) {
                    Image(systemName: service.icon)
                        .font(.title3)
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(service.color.gradient, in: RoundedRectangle(cornerRadius: 10))
                    Text(service.subtitle).font(.subheadline)
                }
            }

            Section("Route") {
                Picker(service.pickupLabel, selection: $pickup) {
                    ForEach(MockData.places) { Text($0.name).tag($0) }
                }
                if service == .werkstatt {
                    Picker("Werkstatt", selection: $workshop) {
                        ForEach(MockData.workshops) { Text($0.name).tag($0) }
                    }
                } else {
                    Picker(service.destinationLabel, selection: $destination) {
                        ForEach(MockData.places) { Text($0.name).tag($0) }
                    }
                }
                if pickup == target {
                    Text("Start und Ziel dürfen nicht gleich sein.")
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
            }

            Section("Zeitpunkt") {
                Toggle("Später planen", isOn: $scheduleLater)
                if scheduleLater {
                    DatePicker("Termin", selection: $date, in: Date()...,
                               displayedComponents: [.date, .hourAndMinute])
                }
            }

            switch service {
            case .heimbringen:
                Section {
                    TextField("Kennzeichen", text: $plate)
                        .textInputAutocapitalization(.characters)
                    Picker("Getriebe", selection: $transmission) {
                        ForEach(Transmission.allCases) { Text($0.rawValue).tag($0) }
                    }
                } header: {
                    Text("Dein Fahrzeug")
                } footer: {
                    Text("Der Fahrer kommt mit einem Klapp-E-Scooter, fährt dich in deinem Auto heim und fährt mit dem Scooter wieder weg.")
                }
            case .werkstatt:
                Section("Auftrag") {
                    Picker("Leistung", selection: $workshopService) {
                        ForEach(MockData.workshopServices, id: \.self) { Text($0).tag($0) }
                    }
                    Toggle("Schlüsselübergabe persönlich", isOn: $keyHandover)
                }
            case .kurier:
                Section("Sendung") {
                    Picker("Größe", selection: $parcelSize) {
                        ForEach(ParcelSize.allCases) { Text($0.rawValue).tag($0) }
                    }
                    TextField("Was wird transportiert?", text: $itemDescription)
                }
            }

            Section("Anmerkung für den Fahrer") {
                TextField("z. B. Klingel bei Müller, 2. Stock", text: $note, axis: .vertical)
                    .lineLimit(2...4)
            }

            Section {
                HStack {
                    Text("Fixpreis")
                    Spacer()
                    Text(price.euro).font(.title3.bold())
                }
                Text("ca. \(Int(pickup.distanceKm(to: target).rounded())) km · Bezahlung per \(app.paymentMethod.rawValue)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section {
                Button(action: book) {
                    Text(scheduleLater ? "Termin buchen" : "Jetzt buchen")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .disabled(!isValid)
            }
        }
        .navigationTitle(service.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if plate.isEmpty { plate = app.defaultPlate }
        }
    }

    private func book() {
        var details: [String] = []
        switch service {
        case .heimbringen:
            details = ["Fahrzeug: \(plate.uppercased())", "Getriebe: \(transmission.rawValue)"]
        case .werkstatt:
            details = ["Leistung: \(workshopService)",
                       keyHandover ? "Schlüssel: persönliche Übergabe" : "Schlüssel: Schlüsselbox"]
        case .kurier:
            details = ["Größe: \(parcelSize.rawValue)", "Inhalt: \(itemDescription)"]
        }

        let id = app.book(service: service, pickup: pickup, destination: target,
                          scheduledFor: scheduleLater ? date : nil,
                          details: details, note: note, price: price)
        // Formular durch die Tracking-Ansicht ersetzen
        app.homePath = NavigationPath([id])
    }
}
