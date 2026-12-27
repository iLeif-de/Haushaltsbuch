import Foundation

/// Beträge werden überall gleich geschrieben, wie kern.euro in Python.
/// Cent als Ganzzahl hinein, "1.234,56 €" heraus.
enum Geld {
    /// Von Hand gesetzt und nicht über einen NumberFormatter. Foundation
    /// schreibt ein geschütztes Leerzeichen vor das Eurozeichen, kern.euro ein
    /// gewöhnliches. Dann stimmen zwei Texte, die gleich aussehen, nicht
    /// überein, und der Vergleich mit dem Orakel in Python meldet Unterschiede,
    /// die keine sind (2026-09-24). Also genau dieselbe Regel wie dort.
    static func euro(_ cent: Int) -> String {
        let vorzeichen = cent < 0 ? "-" : ""
        let betrag = abs(cent)
        var ganze = String(betrag / 100)
        // Tausenderpunkte von rechts nach links
        var stelle = ganze.count - 3
        while stelle > 0 {
            ganze.insert(".", at: ganze.index(ganze.startIndex, offsetBy: stelle))
            stelle -= 3
        }
        return vorzeichen + ganze + String(format: ",%02d €", betrag % 100)
    }

    /// Wie euro, aber ohne Währungszeichen, für ein Feld, in das getippt wird.
    static func ohneEuro(_ cent: Int) -> String {
        euro(cent).replacingOccurrences(of: " €", with: "")
    }

    /// Liest eine getippte Zahl, mit Komma oder Punkt, und liefert Cent.
    /// Leerer Text oder Unsinn ergibt nil, dann wird nichts gebucht.
    static func cent(aus text: String) -> Int? {
        let sauber = text
            .replacingOccurrences(of: "€", with: "")
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: ".", with: "")
            .replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespaces)
        guard !sauber.isEmpty, let betrag = Double(sauber), betrag != 0 else { return nil }
        // Runden statt abschneiden, 0,1 + 0,2 ist in Gleitkomma nicht 0,3
        return Int((betrag * 100).rounded())
    }
}

/// Datumsformate der Datenbank, ISO, und der Anzeige, deutsch.
enum Datumsformat {
    static let iso: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    static func monat(_ datum: Date) -> String {
        String(iso.string(from: datum).prefix(7))
    }

    /// Ein Datum, wie man es hierzulande schreibt, als JJJJ-MM-TT: 5.1.2027,
    /// 05.01.2027, 5.1.27 oder schon 2027-01-05. Nil, wenn es den Tag nicht gibt.
    /// Für das Startdatum der Posten statt Tag und Monat getrennt (2026-12-27).
    static func ausDeutsch(_ text: String) -> String? {
        let sauber = text.trimmingCharacters(in: .whitespaces)
        var tag = 0, monat = 0, jahr = 0
        let punkte = sauber.split(separator: ".", omittingEmptySubsequences: false)
        let striche = sauber.split(separator: "-", omittingEmptySubsequences: false)
        if punkte.count == 3, let t = Int(punkte[0]), let m = Int(punkte[1]), let j = Int(punkte[2]),
           punkte.allSatisfy({ !$0.isEmpty && $0.allSatisfy(\.isASCII) }) {
            tag = t; monat = m; jahr = punkte[2].count == 2 ? 2000 + j : j
        } else if striche.count == 3, striche[0].count == 4, let j = Int(striche[0]),
                  let m = Int(striche[1]), let t = Int(striche[2]) {
            tag = t; monat = m; jahr = j
        } else {
            return nil
        }
        guard (1000...9999).contains(jahr), (1...12).contains(monat) else { return nil }
        let monatText = String(format: "%04d-%02d", jahr, monat)
        guard (1...Monat.tage(monatText)).contains(tag) else { return nil }
        return String(format: "%@-%02d", monatText, tag)
    }

    /// JJJJ-MM-TT als 5.1.2027, ohne führende Nullen, so wie man es tippt.
    static func kurz(_ isoDatum: String) -> String {
        let teile = isoDatum.split(separator: "-")
        guard teile.count == 3, let t = Int(teile[2]), let m = Int(teile[1]) else { return isoDatum }
        return "\(t).\(m).\(teile[0])"
    }

    /// "2026-09-04" wird zu "04.09.2026". Von Hand gesetzt und nicht über einen
    /// Formatierer, der lässt die führende Null am Tag weg, datum_zeigen in
    /// ui/hilfen.py füllt sie auf (2026-09-24).
    static func lesbar(_ isoDatum: String) -> String {
        let teile = isoDatum.split(separator: "-")
        guard teile.count == 3 else { return isoDatum }
        return "\(teile[2]).\(teile[1]).\(teile[0])"
    }

    /// Nur der Monatsname, ohne Jahr, etwa "Oktober".
    static func monatName(_ monat: String) -> String {
        guard let d = iso.date(from: monat + "-01") else { return monat }
        return d.formatted(.dateTime.month(.wide))
    }

    /// Nur Tag und Monat, wie in der Buchungsliste, etwa "24.09.".
    static func tagUndMonat(_ isoDatum: String) -> String {
        let teile = isoDatum.split(separator: "-")
        guard teile.count == 3 else { return isoDatum }
        return "\(teile[2]).\(teile[1])."
    }

    static func monatsname(_ monat: String) -> String {
        guard let d = iso.date(from: monat + "-01") else { return monat }
        return d.formatted(.dateTime.month(.wide).year())
    }
}
