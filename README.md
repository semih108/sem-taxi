# Vorfahrt – iOS-Prototyp (SwiftUI)

Klickbarer Prototyp mit drei Diensten in einer App:
- **Heimbringdienst:** Ein Fahrer fährt dich in deinem eigenen Auto heim.
- **Werkstatt-Service:** Ein Fahrer bringt dein Auto zur Werkstatt.
- **Kurier:** Privatleute mit Auto liefern Pakete, Einkäufe und Möbel.

Dazu kommen ein Fahrer-Modus (online gehen, Aufträge annehmen, Verdienst) und eine simulierte Live-Verfolgung auf der Karte.
Alle Daten sind Beispieldaten, es gibt kein Backend.

**Voraussetzungen:** Mac mit Xcode 15 oder neuer, iOS 17 oder neuer.

## Ohne Mac testen (GitHub + Appetize, kostenlos)
1. Neues Repository auf GitHub anlegen und den **gesamten Inhalt** dieses Ordners hochladen, auch den Ordner `.github`.
   Achtung: Beim Hochladen im Browser werden Ordner mit Punkt manchmal ausgelassen. Mit GitHub Desktop oder `git push` funktioniert es sicher.
2. Auf GitHub den Reiter **Actions** öffnen. Der Build „iOS Simulator Build“ startet automatisch und dauert ca. 5–10 Minuten.
3. Wenn der Build grün ist: den Lauf anklicken und unten unter *Artifacts* **Vorfahrt-Simulator** herunterladen. Das ist eine ZIP-Datei, in der `Vorfahrt-Simulator.zip` steckt.
4. Auf **appetize.io** einen kostenlosen Account anlegen und `Vorfahrt-Simulator.zip` hochladen.
5. Die App läuft jetzt in einem iPhone-Simulator im Browser, auch am Handy.

Wenn der Build rot ist: Im Log den Schritt „Für den iOS-Simulator bauen“ öffnen und die Zeilen mit `error:` kopieren.

## Starten – Variante A (ohne Zusatztools)
1. Xcode → *File → New → Project → iOS → App*
2. Name `Vorfahrt`, Interface **SwiftUI**, Sprache **Swift**
3. Die von Xcode erzeugten Dateien `ContentView.swift` und `VorfahrtApp.swift` löschen
4. Alle `.swift`-Dateien aus dem Ordner `Vorfahrt/` ins Projekt ziehen („Copy items if needed“ anhaken)
5. Beim Target unter *General → Minimum Deployments* **iOS 17.0** einstellen
6. Einen iPhone-Simulator wählen und auf ▶ drücken

## Starten – Variante B (XcodeGen)
```bash
brew install xcodegen
cd Vorfahrt
xcodegen
open Vorfahrt.xcodeproj
```

## Dateien
| Datei | Inhalt |
|---|---|
| `VorfahrtApp.swift` | App-Start und Tab-Leiste |
| `Models.swift` | Dienste, Orte, Buchung, Status, Preisberechnung |
| `MockData.swift` | Beispielorte in Vorarlberg, Werkstätten, Fahrer, Aufträge |
| `AppState.swift` | Zustand und Simulation (wird später durch das Backend ersetzt) |
| `HomeView.swift` | Startseite mit den drei Diensten |
| `BookingFormView.swift` | Buchungsformular, je nach Dienst unterschiedlich |
| `TrackingView.swift` | Karte, Status, Fahrer, Details |
| `BookingsView.swift` | Liste der eigenen Fahrten |
| `DriverView.swift` | Fahrer-Modus |
| `ProfileView.swift` | Profil und Zahlungsart |

## Nächste Schritte zum MVP
- Backend (Firebase oder Supabase): Accounts, Buchungen, Echtzeit-Status
- Echte Adresssuche (`MKLocalSearchCompleter`) statt der festen Ortsliste
- Live-Standort des Fahrers (`CoreLocation`) und Push-Benachrichtigungen
- Bezahlung über Stripe (inkl. Apple Pay) und Auszahlung an die Fahrer
- Rechtliches klären: Gewerbeberechtigung der Fahrer, Versicherung bei Fahrten mit Kundenautos
