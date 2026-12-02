import SwiftUI

@main
struct VorfahrtApp: App {
    @StateObject private var app = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(app)
                .tint(.indigo)
        }
    }
}

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Start", systemImage: "house.fill") }
            BookingsView()
                .tabItem { Label("Fahrten", systemImage: "list.bullet.rectangle") }
            DriverView()
                .tabItem { Label("Fahrer", systemImage: "steeringwheel") }
            ProfileView()
                .tabItem { Label("Profil", systemImage: "person.crop.circle") }
        }
    }
}
