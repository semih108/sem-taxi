import SwiftUI

struct DriverView: View {
    @EnvironmentObject var app: AppState

    private var visibleJobs: [Job] {
        app.openJobs.filter { app.driverServices.contains($0.service) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Toggle(isOn: $app.isDriverOnline.animation()) {
                        Label(app.isDriverOnline ? "Online – du bekommst Aufträge" : "Offline",
                              systemImage: app.isDriverOnline ? "dot.radiowaves.left.and.right" : "moon.zzz")
                    }
                    .tint(.green)
                }

                Section("Heute") {
                    HStack {
                        StatTile(title: "Verdienst", value: app.earningsToday.euro)
                        Divider()
                        StatTile(title: "Erledigt", value: "\(app.jobsDoneToday)")
                    }
                }

                Section {
                    ForEach(ServiceType.allCases) { service in
                        Toggle(isOn: binding(for: service)) {
                            Label(service.title, systemImage: service.icon)
                        }
                    }
                } header: {
                    Text("Welche Dienste bietest du an?")
                }

                if !app.acceptedJobs.isEmpty {
                    Section("Angenommen") {
                        ForEach(app.acceptedJobs) { job in
                            VStack(alignment: .leading, spacing: 8) {
                                JobRow(job: job)
                                Button("Als erledigt markieren") { app.complete(job) }
                                    .buttonStyle(.borderedProminent)
                                    .tint(.green)
                            }
                        }
                    }
                }

                if app.isDriverOnline {
                    Section("Offene Aufträge in deiner Nähe") {
                        if visibleJobs.isEmpty {
                            Text("Gerade keine Aufträge – zum Aktualisieren nach unten ziehen.")
                                .foregroundStyle(.secondary)
                        }
                        ForEach(visibleJobs) { job in
                            VStack(alignment: .leading, spacing: 8) {
                                JobRow(job: job)
                                Button("Annehmen") { app.accept(job) }
                                    .buttonStyle(.borderedProminent)
                            }
                        }
                    }
                } else {
                    Section {
                        Text("Geh online, um Aufträge in deiner Nähe zu sehen.")
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    Text("Hinweis: Wer als Fahrer Geld verdient, braucht je nach Dienst eine Gewerbeberechtigung. Das wird vor dem Start mit der WKO geklärt.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .refreshable { app.refreshJobs() }
            .navigationTitle("Fahrer-Modus")
        }
    }

    private func binding(for service: ServiceType) -> Binding<Bool> {
        Binding(
            get: { app.driverServices.contains(service) },
            set: { isOn in
                if isOn { app.driverServices.insert(service) } else { app.driverServices.remove(service) }
            }
        )
    }
}

private struct StatTile: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.title2.bold())
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct JobRow: View {
    let job: Job

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: job.service.icon)
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(job.service.color, in: RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 2) {
                Text(job.service.title).font(.caption).foregroundStyle(.secondary)
                Text("\(job.from.name) → \(job.to.name)").font(.subheadline.weight(.semibold))
                Text("\(job.whenText) · ca. \(Int(job.distanceKm.rounded())) km")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(job.payout.euro).font(.headline).foregroundStyle(.green)
        }
    }
}
