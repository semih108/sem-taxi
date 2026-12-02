import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        NavigationStack {
            Form {
                Section("Persönlich") {
                    TextField("Name", text: $app.userName)
                    TextField("Standard-Kennzeichen", text: $app.defaultPlate)
                        .textInputAutocapitalization(.characters)
                }

                Section("Bezahlung") {
                    Picker("Zahlungsart", selection: $app.paymentMethod) {
                        ForEach(PaymentMethod.allCases) { Text($0.rawValue).tag($0) }
                    }
                }

                Section("Über die App") {
                    LabeledContent("Version", value: "0.1 (Prototyp)")
                    Text("Dies ist ein klickbarer Prototyp. Buchungen, Fahrer, Preise und Werkstätten sind simuliert.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Profil")
        }
    }
}
