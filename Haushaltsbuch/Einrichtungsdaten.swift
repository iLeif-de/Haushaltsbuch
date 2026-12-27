import Foundation
import Observation

/// Die Eingaben des Einrichtungsassistenten, vier Schritte, und was daraus
/// werden soll. Aufgebaut wie ui/einrichtung.py.
///
/// Geschrieben wird erst am Ende. Jeder Schritt liefert beim Weiterklicken
/// seine Aufträge als Daten, nicht als Funktionen, und sie stehen in der
/// Reihenfolge der Schritte. So lässt sich zurückgehen, ohne dass schon etwas
/// in der Datenbank steht, und der Kontostand wird vor den Posten gesetzt.

/// Name, passende Kategorie und Gruppe für die vorgeschlagenen festen Ausgaben.
/// Die Kategorie ist die Art der Ausgabe, die Gruppe der Lebensbereich. Bei
/// Internet, Handy und den Versicherungen hat die Kategorie bewusst keine
/// Vorgabe, dort entscheidet erst der Posten.
let kandidatenFix: [(name: String, kategorie: String, gruppe: String)] = [
    ("Miete", "Miete", "Wohnen"),
    ("Strom", "Energie", "Wohnen"),
    ("Internet", "Kommunikation", "Wohnen"),
    ("Handy", "Kommunikation", "Persönliches"),
    // Früher nur Versicherung. Das lud dazu ein, hier auch die jährliche Kfz
    // Versicherung einzutragen, die gehört aber in Schritt 4.
    ("Haftpflicht und Hausrat", "Versicherungen", "Wohnen"),
    // Bucht die Bank selbst ab und steht nur auf dem Kontoauszug, deshalb wird
    // sie leicht vergessen, und der Kontostand stimmt dann nicht mehr
    ("Kontoführung", "Gebühren", "Finanzen"),
]

/// Die Namen tragen den Unterschied zwischen Schritt 3 und 4 schon selbst. Ein
/// Tester hielt die festen Ausgaben für alle festen Kosten und suchte dort die
/// Kfz Versicherung. Die Leiste zeigt alle vier von Anfang an.
let schrittNamen = ["Kontostand", "Monatliche Einnahmen", "Monatliche Ausgaben",
                    "Periodische Ausgaben und Rücklagen"]

/// Was am Ende geschrieben wird.
enum Auftrag {
    case startsaldo(cent: Int, datum: String)
    /// Der erste Monat mit Budget, der Monat der ersten Einnahme.
    case budgetAb(monat: String)
    case posten(name: String, betragCent: Int, tag: Int, giltAb: String, kategorie: String,
                intervall: Int, schonVorhanden: Int, gruppe: String?)
    case topf(name: String, rate: Int?, ziel: Int?, zielMonat: String?, schonVorhanden: Int,
              kategorie: String?, gruppe: String?)
}

@Observable
final class Einrichtungsdaten {
    struct Einnahme: Identifiable {
        let id = UUID()
        var name = ""
        var betrag = ""
        /// Die erste Buchung als Datum, etwa 1.1.2027. Ihr Tag ist der Tag im
        /// Monat für alle weiteren (2026-12-27).
        var erstmals = ""
    }

    struct Fixposten: Identifiable {
        let id = UUID()
        var aktiv = false
        var name = ""
        var betrag = ""
        var erstmals = ""
        var kategorie = ""
        var gruppe = ""
    }

    struct Periodisch: Identifiable {
        let id = UUID()
        var name = ""
        var betrag = ""
        var intervall = 12
        /// Die nächste Fälligkeit als Datum, etwa 15.3.2027.
        var faelligAm = ""
        var kategorie = ""
        var gruppe = ""
        var vorhanden = "0"
    }

    struct EigenerTopf: Identifiable {
        let id = UUID()
        var name = ""
        var ziel = ""
        var rate = ""
        var zielmonat = ""
        var vorhanden = "0"
        var kategorie = ""
        var gruppe = ""
    }

    var kontostand = ""
    var kontodatum = Date()
    var einnahmen: [Einnahme]
    var fixposten: [Fixposten]
    var periodisch: [Periodisch]
    var toepfe: [EigenerTopf]
    /// Die Aufträge je Schritt, damit Zurück sie wieder verwirft.
    var plaene: [Int: [Auftrag]] = [:]

    /// Der Vorschlag für eine erste Buchung, der Erste des Monats als Datum.
    static func ersterDes(_ monat: String) -> String { Datumsformat.kurz(monat + "-01") }

    init(vorhandeneKategorien: Set<String>, heuteMonat: String, vormonatEnde: String) {
        einnahmen = [Einnahme(name: "Gehalt", erstmals: Self.ersterDes(heuteMonat))]
        // Eine Kategorie, die es in dieser Datenbank nicht gibt, bleibt leer
        // statt als unwählbarer Wert im Feld zu stehen.
        fixposten = kandidatenFix.map { kandidat in
            Fixposten(name: kandidat.name, erstmals: Self.ersterDes(heuteMonat),
                      kategorie: vorhandeneKategorien.contains(kandidat.kategorie)
                          ? kandidat.kategorie : "",
                      gruppe: kandidat.gruppe)
        }
        periodisch = [Periodisch(faelligAm: Self.ersterDes(Monat.plus(heuteMonat, 12)))]
        toepfe = []
        kontodatum = Datumsformat.iso.date(from: vormonatEnde) ?? Date()
    }

    // MARK: Prüfen

    /// Prüft einen Schritt und liefert seine Aufträge, oder einen Satz, was
    /// fehlt. Geschrieben wird hier nichts.
    func auftraege(schritt: Int, heuteMonat: String) -> Result<[Auftrag], DbFehler> {
        switch schritt {
        case 0: return kontoAuftrag()
        case 1: return einnahmenAuftraege(heuteMonat: heuteMonat)
        case 2: return fixAuftraege(heuteMonat: heuteMonat)
        default: return periodischeAuftraege()
        }
    }

    private func kontoAuftrag() -> Result<[Auftrag], DbFehler> {
        guard !kontostand.trimmingCharacters(in: .whitespaces).isEmpty else { return .success([]) }
        guard let cent = Geld.cent(aus: kontostand) else {
            return .failure(DbFehler(text: "Der Kontostand ist nicht zu lesen."))
        }
        return .success([.startsaldo(cent: cent,
                                     datum: Datumsformat.iso.string(from: kontodatum))])
    }

    /// Tag und Monat aus einem Datum wie 1.1.2027, oder ein Satz, was fehlt.
    private func ersteBuchung(_ text: String, bei name: String) -> Result<(tag: Int, monat: String), DbFehler> {
        guard let iso = Datumsformat.ausDeutsch(text) else {
            return .failure(DbFehler(text: "Das Datum bei \(name) bitte als Tag.Monat.Jahr eintragen, etwa 1.1.2027."))
        }
        return .success((Int(iso.suffix(2)) ?? 1, String(iso.prefix(7))))
    }

    private func einnahmenAuftraege(heuteMonat: String) -> Result<[Auftrag], DbFehler> {
        var raus: [Auftrag] = []
        for zeile in einnahmen {
            let name = zeile.name.trimmingCharacters(in: .whitespacesAndNewlines)
            if name.isEmpty || zeile.betrag.trimmingCharacters(in: .whitespaces).isEmpty {
                continue
            }
            guard let cent = Geld.cent(aus: zeile.betrag) else {
                return .failure(DbFehler(text: "Der Betrag bei \(name) ist nicht zu lesen."))
            }
            let erste: (tag: Int, monat: String)
            switch ersteBuchung(zeile.erstmals, bei: name) {
            case .success(let wert): erste = wert
            case .failure(let fehler): return .failure(fehler)
            }
            raus.append(.posten(name: name, betragCent: abs(cent), tag: erste.tag,
                                giltAb: erste.monat,
                                kategorie: "Gehalt", intervall: 1, schonVorhanden: 0, gruppe: nil))
        }
        // Das Budget beginnt mit dem Monat der ersten Einnahme. Davor gibt es
        // nur den Kontostand, und was dort noch abgeht, mindert ihn (2026-12-27).
        // Vorn, damit Töpfe aus den späteren Schritten erst ab dann sparen.
        let ersterMonat = raus.compactMap { auftrag -> String? in
            if case .posten(_, _, _, let giltAb, _, _, _, _) = auftrag { return giltAb }
            return nil
        }.min()
        if let ersterMonat { raus.insert(.budgetAb(monat: ersterMonat), at: 0) }
        return .success(raus)
    }

    private func fixAuftraege(heuteMonat: String) -> Result<[Auftrag], DbFehler> {
        var raus: [Auftrag] = []
        for zeile in fixposten where zeile.aktiv {
            let name = zeile.name.trimmingCharacters(in: .whitespacesAndNewlines)
            if name.isEmpty || zeile.betrag.trimmingCharacters(in: .whitespaces).isEmpty {
                continue
            }
            guard !zeile.kategorie.isEmpty else {
                return .failure(DbFehler(text: "Bitte eine Kategorie für \(name) wählen."))
            }
            guard let cent = Geld.cent(aus: zeile.betrag) else {
                return .failure(DbFehler(text: "Der Betrag bei \(name) ist nicht zu lesen."))
            }
            let erste: (tag: Int, monat: String)
            switch ersteBuchung(zeile.erstmals, bei: name) {
            case .success(let wert): erste = wert
            case .failure(let fehler): return .failure(fehler)
            }
            raus.append(.posten(name: name, betragCent: -abs(cent), tag: erste.tag,
                                giltAb: erste.monat,
                                kategorie: zeile.kategorie, intervall: 1, schonVorhanden: 0,
                                gruppe: zeile.gruppe.isEmpty ? nil : zeile.gruppe))
        }
        return .success(raus)
    }

    private func periodischeAuftraege() -> Result<[Auftrag], DbFehler> {
        var raus: [Auftrag] = []
        for zeile in periodisch {
            let name = zeile.name.trimmingCharacters(in: .whitespacesAndNewlines)
            if name.isEmpty || zeile.betrag.trimmingCharacters(in: .whitespaces).isEmpty {
                continue
            }
            guard !zeile.kategorie.isEmpty else {
                return .failure(DbFehler(text: "Bitte eine Kategorie für \(name) wählen."))
            }
            let erste: (tag: Int, monat: String)
            switch ersteBuchung(zeile.faelligAm, bei: name) {
            case .success(let wert): erste = wert
            case .failure(let fehler): return .failure(fehler)
            }
            let faellig = erste.monat, tag = erste.tag
            guard let cent = Geld.cent(aus: zeile.betrag) else {
                return .failure(DbFehler(text: "Die Angaben bei \(name) sind nicht zu lesen."))
            }
            let vorhanden = abs(Geld.cent(aus: zeile.vorhanden) ?? 0)
            raus.append(.posten(name: name, betragCent: -abs(cent), tag: tag, giltAb: faellig,
                                kategorie: zeile.kategorie, intervall: zeile.intervall,
                                schonVorhanden: vorhanden,
                                gruppe: zeile.gruppe.isEmpty ? nil : zeile.gruppe))
        }
        for zeile in toepfe {
            let name = zeile.name.trimmingCharacters(in: .whitespacesAndNewlines)
            if name.isEmpty { continue }
            // Leer heißt hier nicht null, sondern nicht angegeben, sonst
            // entstünde stillschweigend ein Topf, der sich nie füllt
            let ziel = zeile.ziel.trimmingCharacters(in: .whitespaces).isEmpty
                ? nil : Geld.cent(aus: zeile.ziel).map { abs($0) }
            let rate = zeile.rate.trimmingCharacters(in: .whitespaces).isEmpty
                ? nil : Geld.cent(aus: zeile.rate).map { abs($0) }
            let getippt = zeile.zielmonat.trimmingCharacters(in: .whitespaces)
            let zielmonat = getippt.isEmpty ? "" : (Monat.ausDeutsch(getippt) ?? "?")
            if zielmonat == "?" {
                return .failure(DbFehler(text: "Den Monat bei \(name) bitte als Monat.Jahr eintragen, etwa 7.2027."))
            }
            // Dieselbe Bedingung wie in topfAnlegen, hier schon vorab geprüft
            if rate == nil, ziel == nil || zielmonat.isEmpty {
                return .failure(DbFehler(text: "Bei \(name) entweder eine Rate oder Ziel und Monat angeben."))
            }
            raus.append(.topf(name: name, rate: rate, ziel: ziel,
                              zielMonat: zielmonat.isEmpty ? nil : zielmonat,
                              schonVorhanden: abs(Geld.cent(aus: zeile.vorhanden) ?? 0),
                              kategorie: zeile.kategorie.isEmpty ? nil : zeile.kategorie,
                              gruppe: zeile.gruppe.isEmpty ? nil : zeile.gruppe))
        }
        return .success(raus)
    }
}
