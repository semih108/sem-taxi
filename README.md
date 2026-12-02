# Vorfahrt – App-Prototyp (.NET MAUI)

Klickbarer Prototyp mit drei Diensten in einer App:
- **Heimbringdienst:** Ein Fahrer fährt dich in deinem eigenen Auto heim.
- **Werkstatt-Service:** Ein Fahrer bringt dein Auto zur Werkstatt.
- **Kurier:** Privatleute mit Auto liefern Pakete, Einkäufe und Möbel.

Dazu kommen ein Fahrer-Modus (online gehen, Aufträge annehmen, Verdienst) und eine simulierte Live-Verfolgung der Fahrt.
Alle Daten sind Beispieldaten, es gibt kein Backend.

## Starten unter Windows (am einfachsten)
1. **Visual Studio 2026** mit der Workload **„.NET Multi-Platform App UI-Entwicklung“** installieren (Visual Studio Installer → Ändern).
2. Repository klonen und `Vorfahrt/Vorfahrt.csproj` in Visual Studio öffnen.
3. Oben als Ziel **„Windows Machine“** wählen und **F5** drücken.

Die App öffnet sich in einem Fenster in Handygröße.

## Auf dem Android-Handy testen
- **Variante A:** In Visual Studio als Ziel einen **Android-Emulator** wählen und F5 drücken.
- **Variante B:** GitHub baut bei jedem Push automatisch eine APK. Dazu auf GitHub **Actions** → letzter Lauf → unter *Artifacts* **Vorfahrt-Android-APK** herunterladen. Die APK aufs Handy kopieren und installieren („Installation aus unbekannten Quellen“ erlauben).

## iOS
Der Code ist derselbe. Zum Bauen für iPhone braucht es aber einen Mac (oder einen Cloud-Mac) und einen Apple-Developer-Account. Das lohnt sich erst später.

## Aufbau
| Ordner/Datei | Inhalt |
|---|---|
| `Models/Models.cs` | Dienste, Orte, Buchung, Status, Fahrer, Aufträge, Preisberechnung |
| `Models/MockData.cs` | Beispielorte in Vorarlberg, Werkstätten, Fahrer, Aufträge |
| `Services/AppState.cs` | Zentraler Zustand und Simulation (wird später durch ein Backend ersetzt) |
| `ViewModels/` | Logik für das Buchungsformular und die Fahrt-Verfolgung |
| `Views/` | Start, Buchung, Verfolgung, Fahrten, Fahrer-Modus, Profil |

## Nächste Schritte zum MVP
- Backend mit ASP.NET Core + SignalR (Accounts, Buchungen, Echtzeit-Status)
- Karte (`Microsoft.Maui.Controls.Maps`) und echte Adresssuche
- Live-Standort des Fahrers und Push-Benachrichtigungen
- Bezahlung über Stripe und Auszahlung an die Fahrer
- Rechtliches klären: Gewerbeberechtigung der Fahrer, Versicherung bei Fahrten mit Kundenautos
