<p align="center">
  <img src="../Haushaltsbuch/Assets.xcassets/AppIcon.appiconset/icon_256x256.png" width="128" alt="Symbol des Haushaltsbuchs">
</p>

<h1 align="center">Haushaltsbuch</h1>

<p align="center">
  Wie viel bleibt diesen Monat? Wofür ging das Geld raus? Wird es mehr oder weniger?<br>
  Ein Haushaltsbuch für den Mac.
</p>

---

Das Haushaltsbuch zeigt, was vom Monatsbudget übrig ist. Wiederkehrende Posten und Rücklagen fließen in die Übersicht ein. Es ist kein Finanzplaner, keine Buchhaltung und keine Vermögensverwaltung. Es hilft dabei, den Überblick über ein Monatsbudget zu behalten, und hört da auf.

*Die Oberfläche ist deutschsprachig.*

## Was es kann

- **Die große Zahl:** Einnahmen minus feste Ausgaben minus Rücklagen minus das, was diesen Monat schon ausgegeben wurde.
- **Feste Posten**, einmal angelegt, werden jeden Monat von selbst gebucht. Betragsänderungen gelten ab einem gewählten Monat.
- **Einrichten an jedem Tag:** Das Budget beginnt mit der ersten Einnahme. Bis dahin zeigt das Programm nur den Kontostand, was vorher noch abgeht, mindert nur ihn.
- **Töpfe** für seltene Ausgaben wie Versicherungen, Urlaub oder Anschaffungen. Das Programm legt monatlich anteilig zurück.
- **Auswertung** über zwölf Monate, nach festen und variablen Ausgaben und nach Kategorien, mit Vergleich zum Vormonat.
- **Außerplanmäßige Ausgaben**, die den Kontostand senken, aber das Monatsbudget nicht treffen.
- **Kurzbefehle, Siri und Spotlight**: Ausgaben und Einnahmen erfassen, den Monatsstand abfragen. Buchungen vom iPhone kommen über einen Kurzbefehl und iCloud Drive.
- **Ganz mit der Tastatur** bedienbar.
- **Deine Daten bleiben deine:** Keine Anmeldung, kein Konto, keine Bankverbindung. Alles liegt in einer SQLite-Datei in deinem iCloud Drive, dazu monatliche Sicherungen auf dem Mac. Buchungen lassen sich als CSV ausgeben.

## Voraussetzungen

- macOS 26 oder neuer, Apple Silicon (M1 oder neuer)
- Zum Bauen: Xcode und [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)

## Bauen

Eine fertige App zum Herunterladen gibt es nicht. Das Haushaltsbuch wird selbst aus dem Quelltext gebaut.

Die Xcode-Projektdatei wird aus `project.yml` erzeugt und liegt nicht im Repository.

```sh
xcodegen generate
open Haushaltsbuch.xcodeproj
```

**Signierung:** Damit macOS die Aktionen für Kurzbefehle, Siri und Spotlight anbietet, muss die App mit einem Entwicklerteam signiert sein. Ein kostenloses Personal Team reicht; die App läuft damit auch nach 7 Tagen weiter, ein kostenpflichtiger Account ist nicht nötig. Lege dafür `Config/Signing.local.xcconfig` an (wird von Git ignoriert):

```
DEVELOPMENT_TEAM = DEINETEAMID
CODE_SIGN_IDENTITY = Apple Development
CODE_SIGNING_REQUIRED = YES
HAUSHALT_KENNUNG = de.deinname.haushaltsbuch
```

Die Kennung muss eine eigene sein, denn die vorgegebene ist schon von einem anderen Team registriert.

Ohne diese Datei baut und läuft das Programm trotzdem, ad hoc signiert und nur ohne Kurzbefehle, Siri und Spotlight.

**Installieren:** `./bauen.sh` ausführen und `dist/Haushaltsbuch.app` in den Ordner Programme ziehen. Das Skript verlangt die Signierung mit einem Entwicklerteam wie oben beschrieben.

**Weitere Befehle** im Projektordner:

| Befehl | Wirkung |
|---|---|
| `./bauen.sh` | Prüfungen ausführen und die App in `dist` bauen |
| `./demo.sh` | eine Demodatenbank anlegen und das Programm damit öffnen; die echte Datenbank bleibt unberührt |
| `xcodebuild test -project Haushaltsbuch.xcodeproj -scheme Haushaltsbuch` | nur die Prüfungen |

## Wo die Daten liegen

| Was | Ort |
|---|---|
| Datenbank | iCloud Drive, Ordner `Haushaltsbuch`, Datei `haushaltsbuch.sqlite` |
| Sicherungen | `~/Library/Application Support/Haushaltsbuch/backup` |

## Aufbau

| Ordner | Inhalt |
|---|---|
| `Haushaltsbuch` | das Programm (SwiftUI) |
| `Haushaltsbuch/Kern` | Datenbank, Schema, Migrationen und Berechnungen |
| `Kurzbefehle` | Aktionen für Kurzbefehle, Siri und Spotlight |
| `HaushaltsbuchTests` | Prüfungen |
| `Demodaten` | Werkzeug für die Demodatenbank |
| `Bildprobe`, `Tastentest` | kleine Entwicklungswerkzeuge |
| `Docs/Anleitung Haushaltsbuch.pdf` | die Anleitung, die das Programm im Menü Hilfe zeigt |
| `Docs/spec.md` | was das Programm tut, aus Sicht der Nutzer |
| `Docs/kurzbefehle.md` | Kurzbefehle, Siri und Buchungen vom iPhone, mit Dateiformat |

## Ohne Gewähr, ohne Support

Das Haushaltsbuch ist ein privates Hobbyprojekt, entstanden in meiner Freizeit. Es wird so bereitgestellt, wie es ist, ohne Gewähr und ohne Support: Ich sage weder Fehlerfreiheit noch Weiterentwicklung zu, und auch keine Antworten auf Fehlermeldungen oder Fragen. Die Nutzung erfolgt auf eigene Gefahr; sichere vorher deine Daten.

*English:* Private hobby project, no warranty and no support. Use at your own risk.

## Lizenz

Das Haushaltsbuch steht unter der [MIT-Lizenz](../LICENSE).
