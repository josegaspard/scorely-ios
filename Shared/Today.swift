import Foundation

/// Datos compartidos entre la app y el widget (App Group) + el JSON público de scorely.tv para «Tus partidos de hoy».
enum AppGroup {
    static let id = "group.bet.scorely.app"
    static var defaults: UserDefaults { UserDefaults(suiteName: id) ?? .standard }
    static var edition: String { defaults.string(forKey: "edition") ?? "es-mx" }
    /// Equipos con aviso del usuario, «lid:id,lid:id» (los copia la app desde la web: localStorage sc_teams)
    static var teams: String { defaults.string(forKey: "teams") ?? "" }
}

struct TodaySide: Codable, Hashable {
    let id: String
    let name: String
    let score: String?
    let logo: String?
}

struct TodayMatch: Codable, Hashable {
    let lid: String
    let id: String
    let league: String
    let sport: String
    let date: String
    let state: String   // pre · in · post
    let clock: String
    let fav: Bool
    let home: TodaySide
    let away: TodaySide
    let url: String?

    var uid: String { "\(lid):\(id)" }

    private static let parsers: [DateFormatter] = ["yyyy-MM-dd'T'HH:mmX", "yyyy-MM-dd'T'HH:mm:ssX", "yyyy-MM-dd'T'HH:mm:ss.SSSX"].map {
        let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = $0; return f
    }
    var kickoff: Date? { Self.parsers.lazy.compactMap { $0.date(from: self.date) }.first }

    /// scorely://<ruta> abre el partido dentro de la app (el widget no puede abrir Safari)
    var appURL: URL? {
        guard let u = url.flatMap(URL.init(string:)) else { return nil }
        return URL(string: "scorely://" + u.path.trimmingCharacters(in: CharacterSet(charactersIn: "/")) + "/")
    }
}

struct TodayResponse: Codable {
    let loc: String
    let day: String
    let updated: String
    let matches: [TodayMatch]

    var hasLive: Bool { matches.contains { $0.state == "in" } }

    static let sample = TodayResponse(loc: "es-mx", day: "", updated: "", matches: [
        TodayMatch(lid: "mex.1", id: "1", league: "Liga MX", sport: "soccer", date: "2026-11-09T19:00Z", state: "in", clock: "67'", fav: true,
                   home: TodaySide(id: "1", name: "América", score: "2", logo: nil), away: TodaySide(id: "2", name: "Cruz Azul", score: "1", logo: nil), url: nil),
        TodayMatch(lid: "esp.1", id: "2", league: "LaLiga", sport: "soccer", date: "2026-11-09T20:00Z", state: "pre", clock: "", fav: false,
                   home: TodaySide(id: "3", name: "Real Madrid", score: nil, logo: nil), away: TodaySide(id: "4", name: "Sevilla", score: nil, logo: nil), url: nil),
        TodayMatch(lid: "eng.1", id: "3", league: "Premier League", sport: "soccer", date: "2026-11-09T16:30Z", state: "post", clock: "", fav: false,
                   home: TodaySide(id: "5", name: "Arsenal", score: "3", logo: nil), away: TodaySide(id: "6", name: "Chelsea", score: "0", logo: nil), url: nil),
    ])
}

enum TodayAPI {
    static func url(edition: String = AppGroup.edition, teams: String = AppGroup.teams) -> URL {
        var c = URLComponents(string: "https://scorely.tv/api/app/hoy")!
        c.queryItems = [URLQueryItem(name: "loc", value: edition)] + (teams.isEmpty ? [] : [URLQueryItem(name: "teams", value: teams)])
        return c.url!
    }

    static func fetch(edition: String = AppGroup.edition, teams: String = AppGroup.teams, completion: @escaping (TodayResponse?) -> Void) {
        var req = URLRequest(url: url(edition: edition, teams: teams), cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        req.setValue("ScorelyApp-iOS-Widget/1.0", forHTTPHeaderField: "User-Agent")
        URLSession.shared.dataTask(with: req) { data, resp, _ in
            guard let data, (resp as? HTTPURLResponse)?.statusCode == 200 else { return completion(nil) }
            completion(try? JSONDecoder().decode(TodayResponse.self, from: data))
        }.resume()
    }
}

/// Textos del widget por idioma de la edición
struct TodayStrings {
    let title, empty, live, final, widgetName, widgetDesc: String
    static func `for`(_ edition: String) -> TodayStrings {
        switch edition.prefix(2) {
        case "pt": return TodayStrings(title: "Seus jogos de hoje", empty: "Hoje não há jogos das suas ligas.", live: "Ao vivo", final: "Fim",
                                       widgetName: "Seus jogos de hoje", widgetDesc: "Placar ao vivo dos seus times e das ligas da sua edição.")
        case "en": return TodayStrings(title: "Your matches today", empty: "No matches from your leagues today.", live: "Live", final: "FT",
                                       widgetName: "Your matches today", widgetDesc: "Live scores for your teams and your edition's leagues.")
        default: return TodayStrings(title: "Tus partidos de hoy", empty: "Hoy no hay partidos de tus ligas.", live: "En vivo", final: "Final",
                                     widgetName: "Tus partidos de hoy", widgetDesc: "Marcadores en vivo de tus equipos y de las ligas de tu edición.")
        }
    }
}
