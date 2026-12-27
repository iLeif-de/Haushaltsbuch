# Kurzbefehle, Siri und Buchungen vom iPhone

Stand Fassung 2.1. Dieses Dokument erklärt, warum
das Haushaltsbuch Aktionen für Kurzbefehle hat und Buchungen als Dateien vom
iPhone annimmt, was damit geht, wo die Grenzen liegen und wie es gebaut ist.

## Warum

Das Haushaltsbuch lebt vom Eintragen. Am Mac geht das schnell über die
Schnelleingabe, aber die meisten Ausgaben passieren unterwegs, an der Kasse,
an der Tankstelle, im Café. Bis man wieder am Mac sitzt, ist der Bon vergessen.

Ein eigenes Programm für das iPhone gibt es bewusst nicht. Es müsste gebaut,
signiert und an jeden Nutzer verteilt werden, und das geht ohne App Store und
bezahlten Entwicklerzugang nicht. Kurzbefehle dagegen hat jedes iPhone, und
iCloud Drive teilt sich das iPhone ohnehin mit dem Mac.

Daraus ergeben sich zwei Wege.

1. **Auf dem Mac** stellt das Programm Aktionen bereit, die Kurzbefehle,
   Spotlight und Siri direkt aufrufen. Das ist der Weg über App Intents.
2. **Auf dem iPhone** schreibt ein Kurzbefehl je Buchung eine kleine JSON Datei
   in iCloud Drive, und das Programm auf dem Mac bucht sie. Das ist der Weg
   über den Eingang.

Beide Wege buchen genau so, wie die Schnelleingabe bucht. Es gibt keine
zweite Buchungslogik.

## Was geht

### Auf dem Mac, Aktionen für Kurzbefehle

Drei Aktionen stehen in der App Kurzbefehle unter Haushaltsbuch.

| Aktion | Eingaben | Antwort |
| --- | --- | --- |
| Ausgabe erfassen | Betrag, Kategorie, wahlweise Datum, Notiz, Gruppe, Topf, außerplanmäßig | Satz wie 42,80 € für Lebensmittel gebucht, dazu was diesen Monat bleibt |
| Einnahme erfassen | wie oben, ohne Topf | wie oben |
| Was bleibt diesen Monat | keine | Satz mit Budget, frei Verfügbarem und Warnung, dazu ein Monatsstand |

Kategorien und Töpfe stehen zur Auswahl, die Favoriten zuerst. Gemerkt wird
die Kategorie selbst und nicht ihr Name, ein späteres Umbenennen bricht einen
Kurzbefehl also nicht. Gruppen werden vorgeschlagen, eine neue darf man
hinschreiben.

Der **Monatsstand** ist kein Wörterbuch, sondern ein Objekt mit benannten
Eigenschaften. In Kurzbefehlen tippt man auf die Variable und wählt direkt aus.

- Monat
- Bleibt bis Monatsende
- Frei verfügbar
- Kontostand
- Rücklagen gesamt
- Einnahmen, Ausgaben und Rücklagen diesen Monat, wie die drei Karten der Übersicht
- Außerplanmäßig
- Budget ausgegeben in Prozent und Monat vorbei in Prozent
- Warnung

Beträge sind echte Eurobeträge, mit denselben Vorzeichen wie in der Übersicht.

**Siri** startet eine Aktion über den Namen eines eigenen Kurzbefehls. Wer
einen Kurzbefehl Was bleibt nennt und darin die Aktion aufruft, sagt Hey Siri,
Was bleibt. Die eingebauten Sätze der App, etwa Was bleibt diesen Monat im
Haushaltsbuch, ordnet Siri auf macOS 27 in Deutsch nicht zu.

**Spotlight** findet die Aktionen ab macOS 26.

### Auf dem iPhone, Buchungen als Datei

Ein Kurzbefehl auf dem iPhone legt je Buchung eine Datei in
iCloud Drive, Ordner Haushaltsbuch, Unterordner Eingang. Läuft das Programm auf
dem Mac, ist die Buchung etwa eine Sekunde, nachdem iCloud die Datei gebracht
hat, gebucht und in der Übersicht zu sehen. Läuft es nicht, wird sie beim
nächsten Start gebucht.

Zwei Arten von Kurzbefehl haben sich bewährt.

**Mit Siri, ein Satz.** Hey Siri, Buchung. Siri fragt, was ausgegeben wurde,
man sagt Tanken 50 Euro. Der Kurzbefehl schickt den Satz, das Programm sucht
darin Kategorie und Betrag.

| gesagt | gebucht |
| --- | --- |
| Tanken 50 Euro | Tanken, 50,00 € |
| mache eine Buchung mit Tanken und 50 € | Tanken, 50,00 € |
| 12,40 € für Lebensmittel | Lebensmittel, 12,40 € |
| Lebensmittel 12 Euro 40 | Lebensmittel, 12,40 € |
| Lebensmittel eins Euro | Lebensmittel, 1,00 € |
| Tanken zwölf Euro und vierzig Cent | Tanken, 12,40 € |
| Lebensmittel fünfzig Cent | Lebensmittel, 0,50 € |
| Einnahme Gehalt 3.200 Euro | Einnahme, Gehalt, 3.200,00 € |

**Zum Tippen, mit Auswahl.** Der Kurzbefehl liest die Favoriten aus
kategorien.json, zeigt sie zur Auswahl und fragt nach Betrag und Notiz.

Umgekehrt kann ein Kurzbefehl auf dem iPhone **Was bleibt** anzeigen oder
vorlesen, aus stand.json. Das ist der Stand vom letzten Mal, als das Programm
auf dem Mac lief. Läuft es über Nacht, frischt es den Stand beim Tageswechsel
auf, am Monatsersten steht dort also schon der neue Monat.

### Die Kurzbefehle zum Nachbauen

Beide lassen sich bequem auf dem Mac in der App Kurzbefehle bauen, iCloud
bringt sie auf das iPhone.

**Buchung, mit Siri**

1. Nach Eingabe fragen, Text, Frage Was hast du ausgegeben?
2. Datum formatieren, aktuelles Datum, eigenes Format `yyyy-MM-dd`
3. Wörterbuch mit `text` gleich der Eingabe und `datum` gleich dem formatierten Datum
4. Namen festlegen, `buchung-` und die aktuelle Zeit als `yyyyMMdd-HHmmss`, dann `.json`
5. Datei sichern, iCloud Drive, `Haushaltsbuch/Eingang`, Fragen, wo gesichert werden soll, aus

**Buchung, mit Auswahl**

1. Datei abrufen, `Haushaltsbuch/kategorien.json`
2. Wörterbuch abrufen
3. Wörterbuchwert abrufen, Schlüssel `favoriten`
4. Aus Liste auswählen
5. Nach Eingabe fragen, Zahl, Betrag
6. Nach Eingabe fragen, Text, Notiz
7. Datum formatieren wie oben
8. Wörterbuch mit `art` ausgabe, `betrag`, `kategorie`, `notiz` und `datum`
9. Namen festlegen und Datei sichern wie oben

**Was bleibt, auf dem iPhone**

1. Datei abrufen, `Haushaltsbuch/stand.json`
2. Wörterbuchwert abrufen, Schlüssel `satz`
3. Ergebnis anzeigen oder Text sprechen

Wichtig ist die Uhrzeit im Dateinamen. Zwei Dateien mit demselben Namen bringt
iCloud durcheinander, bevor der Mac sie liest.

## Das Dateiformat

Eine Datei je Buchung, ein JSON Objekt, Name beliebig mit Endung `.json`.

```json
{"art": "ausgabe", "betrag": 42.80, "kategorie": "Lebensmittel",
 "datum": "2026-09-27", "notiz": "Wochenmarkt"}
```

| Feld | Pflicht | Bedeutung |
| --- | --- | --- |
| `betrag` | ja, außer bei `text` | positiv, als Zahl oder Text, `42.80`, `"42,80"`, `"1.234,50 €"` |
| `kategorie` | ja, außer bei `text` | Name einer aktiven Kategorie, Groß und Kleinschreibung egal |
| `text` | statt der beiden | ein gesprochener Satz, daraus werden Kategorie, Betrag und Art gelesen |
| `art` | nein | `ausgabe`, die Vorgabe, oder `einnahme` |
| `datum` | nein | `JJJJ-MM-TT`, ein Zeitstempel geht auch, ohne gilt der Tag, an dem die Datei entstand |
| `notiz` | nein | wie in der Schnelleingabe |
| `gruppe` | nein | übersteuert die Gruppe der Kategorie |
| `topf` | nein | Name eines Topfs, aus dem bezahlt wird, nur bei Ausgaben |
| `ausserplanmaessig` | nein | `true`, trifft dann das Monatsbudget nicht |

Was einzeln angegeben ist, gilt vor dem, was im Satz steht. Im Satz zählt eine
Kategorie nur als ganzes Wort, sonst fände sich Haushalt in Haushaltsbuch, bei
mehreren gewinnt der längste Name. Siri schreibt Zahlen bis zwölf als Wort, eins statt 1, deshalb liest das Programm auch Zahlwörter bis 9999, die in einem Wort stehen, etwa zwölf, einundzwanzig, dreihundertfünfzig oder tausendzweihundert. Ein zählt immer als Zahl, eine, einen und einem nur vor Euro oder Cent, sonst sind sie der Artikel wie in mache eine Buchung. Stehen mehrere Zahlen im Satz, gewinnt die direkt vor Euro. Halbe Beträge wie anderthalb Euro und Zahlen mit Leerzeichen dazwischen, zwei hundert, versteht es nicht, Siri schreibt ab dreizehn ohnehin Ziffern. Ein Punkt vor genau drei Ziffern ist ein
Tausenderpunkt, 3.200 sind also dreitausendzweihundert.

Zurück zum iPhone schreibt das Programm zwei Dateien neben die Datenbank, nur
wenn sich etwas geändert hat, damit iCloud nicht bei jedem Blättern neu lädt.

- **kategorien.json** mit `kategorien`, allen aktiven, Favoriten zuerst, mit
  `favoriten`, den höchstens acht Kacheln, und mit `toepfe`
- **stand.json** mit `monat`, `bleibt`, `frei_verfuegbar`, `kontostand`,
  `budget_ausgegeben_prozent`, `monat_vorbei_prozent`, `warnung` und `satz`,
  dem fertigen Satz zum Vorlesen. Liegt der Monat vor dem Beginn des Budgets,
  steht dazu `budget_ab` (JJJJ-MM), und `satz` nennt statt Bleibt den Beginn
  des Budgets und den Kontostand

## Die Ordner in iCloud Drive

```text
Haushaltsbuch/
    haushaltsbuch.sqlite        die Datenbank, nur das Programm schreibt hinein
    kategorien.json             für den Kurzbefehl, vom Programm geschrieben
    stand.json                  für den Kurzbefehl, vom Programm geschrieben
    Eingang/                    hier legt das iPhone Buchungen ab
        Übernommen/             gebuchte Dateien, zum Nachsehen
        Fehler/                 Dateien, die sich nicht buchen ließen
```

Gelöscht wird nichts. Eine Datei in Fehler lässt sich reparieren und zurück in
den Eingang legen. Eine Datei aus Übernommen zurückzulegen bucht sie nicht noch
einmal, solange sie unverändert ist.

## Grenzen

- **Werte im Aufruf an Siri** gehen nur bei Aktionen eines Programms, und die
  laufen nur auf dem Mac. Hey Siri, Buchung Tanken 50 Euro in einem Zug geht
  auf dem iPhone deshalb nicht, es braucht die Rückfrage.
- **Kurzbefehle auf dem iPhone** können keine Aktion eines Mac Programms
  ausführen. Darum der Umweg über Dateien.
- **Der Mac muss laufen**, damit gebucht wird, und iCloud muss die Datei
  gebracht haben. Meist sind das Sekunden, selten eine Minute oder mehr.
- **Keine Bestätigung auf dem iPhone.** Der Kurzbefehl weiß nicht, ob die
  Buchung ankam. Stand.json zeigt es erst, wenn der Mac gebucht hat.
- **macOS 26** braucht das Programm ab Fassung 2.1, für die Aktionen in
  Spotlight.
- **Die Signatur** braucht eine Team ID. Ad hoc signiert findet Kurzbefehle
  die Aktionen, kann sie aber nicht ausführen. Das kostenlose Personal Team der
  Apple ID in Xcode genügt, siehe die README des Repositorys. Ob die Aktionen damit auch auf
  anderen Macs laufen und was nach einem Jahr beim Ablauf des Zertifikats
  geschieht, ist noch offen.

## Wie es gebaut ist

### Aktionen auf dem Mac

`Kurzbefehle/Kurzbefehle.swift` enthält die drei App Intents, die
Auswahllisten für Kategorie und Topf als AppEntity, die Vorschläge für Gruppen
und den Monatsstand als TransientAppEntity. Der Ordner gehört nur zum
Programm und nicht zur Bildprobe, sonst stünden die Aktionen doppelt im System.

Die Aktionen laufen im Programm selbst. Das System startet es dafür bei Bedarf
ohne Fenster. Über den AppDependencyManager bekommen sie denselben Speicher
wie die Oberfläche, eine offene Übersicht zeigt eine neue Buchung also sofort.
Keine Aktion legt je eine Datenbank an. Steht der Umzug von Fassung 1.2 noch
aus oder ist nichts eingerichtet, lehnt sie mit einem Satz ab, was zu tun ist.

### Der Eingang

```text
iPhone                    iCloud Drive                 Mac
Kurzbefehl  ──schreibt──▶ Eingang/buchung-….json ──▶  Eingangswaechter meldet
                                                      Eingang.einlesen bucht
                                                      Datei nach Übernommen
                          stand.json  ◀──schreibt──   Eingang.auskunft
```

`Haushaltsbuch/Kern/Eingang.swift` liest und bucht, ohne Oberfläche,
geprüft in `EingangTests.swift`.

- **Wann gelesen wird.** Beim Start, beim Wechsel zum Programm, eine Sekunde
  nach jeder Änderung im Ordner und einmal pro Minute als Netz. Die Änderungen
  meldet `Eingangswaechter.swift` über die Dateisystemereignisse des Ordners.
  Eine NSMetadataQuery ginge nicht, sie sieht in iCloud nur den eigenen
  Container eines Programms.
- **Nie doppelt.** Jede Buchung trägt `quelle` gleich `import` und in
  `import_hash` ein Merkmal aus Name, Inhalt und Änderungszeit der Datei.
  Der eindeutige Index darauf verhindert, dass dieselbe Datei zweimal gebucht
  wird, auch nach einem Absturz zwischen Buchen und Verschieben oder wenn zwei
  Macs gleichzeitig lesen. Beide Spalten waren für den Bankimport schon im
  Schema, es bleibt unverändert. Zuerst war das Merkmal nur der Name, dann ging
  eine Buchung verloren, sobald ein Name zweimal vorkam.
- **iCloud Platzhalter.** Eine Datei, die noch nicht auf dem Mac liegt,
  erscheint als `.name.json.icloud`. Das Programm fordert sie an und nimmt sie
  beim nächsten Mal.
- **Halb geschrieben.** Ist eine Datei unlesbar und jünger als zehn Sekunden,
  schreibt iCloud vielleicht noch daran. Sie bleibt eine Runde liegen, statt
  unter Fehler zu landen.
- **Buchen.** In einem Stück mit `Kern.buchen`, derselben Funktion wie die
  Schnelleingabe. Danach liest der Speicher neu, und die Übersicht nennt, was
  vom iPhone kam, mit einem Knopf Ausblenden.
- **Der Satz.** `Eingang.satzLesen` sucht die Kategorie als ganzes Wort, den
  Betrag als erste Zahl oder als 12 Euro 40 und das Wort Einnahme.
- **Die Auskunft.** `Eingang.auskunft` schreibt kategorien.json und
  stand.json nach jedem Laden des Speichers, aber nur, wenn sich ihr Inhalt
  geändert hat.
- **Der neue Tag.** Das Programm rechnet mit dem Tag, an dem es gestartet
  wurde. Jede Minute und beim Wechsel zum Programm prüft `Speicher.tagPruefen`,
  ob ein neuer Tag begonnen hat, rückt dann Kern und laufenden Monat weiter,
  schreibt beim Monatswechsel die Monatssicherung und lädt neu. Ohne das blieb
  stand.json bis zum nächsten Start beim Starttag stehen.

### Wo was steht

| Datei | Inhalt |
| --- | --- |
| `Kurzbefehle/Kurzbefehle.swift` | Aktionen, Auswahllisten, Monatsstand, Siri Sätze |
| `Haushaltsbuch/Kern/Eingang.swift` | Lesen, Buchen, Satz, Auskunft |
| `Haushaltsbuch/Eingangswaechter.swift` | Beobachten des Ordners |
| `Haushaltsbuch/Speicher.swift` | `eingangLesen`, `tagPruefen`, Hinweis für die Übersicht |
| `Haushaltsbuch/HaushaltsbuchApp.swift` | Speicher für die Aktionen, Minute und Wechsel zum Programm |
| `HaushaltsbuchTests/EingangTests.swift` | Prüfungen zum Eingang |
| `project.yml` | Signatur mit Team ID, macOS 26 |
