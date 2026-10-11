import Foundation

/// Las 9 ediciones de scorely.bet (mismas rutas que la web) + textos de la interfaz nativa por idioma.
struct Edition: Equatable {
    let code: String      // es-pe, pt-br, en-gb…
    let flag: String
    let name: String

    var lang: String { String(code.prefix(2)) }
    var home: URL { URL(string: "https://scorely.bet/\(code)/")! }
    var results: URL { URL(string: "https://scorely.bet/\(code)/\(lang == "en" ? "results" : "resultados")/")! }
    var news: URL { URL(string: "https://scorely.bet/\(code)/\(lang == "en" ? "news" : "noticias")/")! }
    var account: URL { URL(string: "https://scorely.bet/\(code)/\(lang == "en" ? "account" : lang == "pt" ? "conta" : "cuenta")/")! }
    var contact: URL {
        URL(string: "https://scorely.bet/\(code)/" + (lang == "en" ? "about/#contact" : lang == "pt" ? "sobre-o-scorely/#contato" : "sobre-scorely/#contacto"))!
    }
    var privacy: URL { URL(string: lang == "en" ? "https://scorely.bet/en-gb/privacy/" : "https://scorely.bet/privacidad/")! }
    var t: Strings { Strings.for(lang) }

    static let all: [Edition] = [
        Edition(code: "es-pe", flag: "🇵🇪", name: "Perú"),
        Edition(code: "es-mx", flag: "🇲🇽", name: "México"),
        Edition(code: "es-co", flag: "🇨🇴", name: "Colombia"),
        Edition(code: "es-cl", flag: "🇨🇱", name: "Chile"),
        Edition(code: "es-ar", flag: "🇦🇷", name: "Argentina"),
        Edition(code: "es-es", flag: "🇪🇸", name: "España"),
        Edition(code: "pt-br", flag: "🇧🇷", name: "Brasil"),
        Edition(code: "en-gb", flag: "🇬🇧", name: "United Kingdom"),
        Edition(code: "en-us", flag: "🇺🇸", name: "United States"),
    ]

    private static let key = "scorely.edition"

    /// Edición guardada; si no hay, la que corresponde a la región del teléfono (o nil para preguntar).
    static var saved: Edition? {
        if let arg = UserDefaults.standard.string(forKey: "edition"), let e = all.first(where: { $0.code == arg }) { return e }
        guard let code = UserDefaults.standard.string(forKey: key) else { return nil }
        return all.first { $0.code == code }
    }

    static func save(_ e: Edition) { UserDefaults.standard.set(e.code, forKey: key) }

    static var suggested: Edition {
        let region = (Locale.current.regionCode ?? "").lowercased()
        return all.first { $0.code.hasSuffix("-" + region) }
            ?? (Locale.preferredLanguages.first?.hasPrefix("pt") == true ? all[6]
                : Locale.preferredLanguages.first?.hasPrefix("en") == true ? all[8] : all[1])
    }
}

struct Strings {
    let today, results, news, settings: String
    let chooseEdition, chooseEditionBody, edition, account, privacy, contact, clearCache, cacheCleared, version, about, aboutBody: String
    let offlineTitle, offlineBody, retry, cancel: String

    static func `for`(_ lang: String) -> Strings {
        switch lang {
        case "pt": return Strings(
            today: "Hoje", results: "Resultados", news: "Notícias", settings: "Ajustes",
            chooseEdition: "Escolha sua edição", chooseEditionBody: "Partidas, horários e notícias do seu país. Você pode mudar depois em Ajustes.",
            edition: "Edição", account: "Minha conta", privacy: "Política de privacidade", contact: "Contato", clearCache: "Limpar cache",
            cacheCleared: "Cache limpo", version: "Versão", about: "Sobre", aboutBody: "Placar ao vivo, tabelas, estatísticas e notícias. Scorely não aceita apostas.",
            offlineTitle: "Sem conexão", offlineBody: "Verifique sua internet e tente novamente.", retry: "Tentar de novo", cancel: "Cancelar")
        case "en": return Strings(
            today: "Today", results: "Results", news: "News", settings: "Settings",
            chooseEdition: "Choose your edition", chooseEditionBody: "Matches, kick-off times and news for your country. You can change it later in Settings.",
            edition: "Edition", account: "My account", privacy: "Privacy policy", contact: "Contact", clearCache: "Clear cache",
            cacheCleared: "Cache cleared", version: "Version", about: "About", aboutBody: "Live scores, tables, stats and news. Scorely does not take bets.",
            offlineTitle: "No connection", offlineBody: "Check your internet connection and try again.", retry: "Try again", cancel: "Cancel")
        default: return Strings(
            today: "Hoy", results: "Resultados", news: "Noticias", settings: "Ajustes",
            chooseEdition: "Elige tu edición", chooseEditionBody: "Partidos, horarios y noticias de tu país. Puedes cambiarla luego en Ajustes.",
            edition: "Edición", account: "Mi cuenta", privacy: "Política de privacidad", contact: "Contacto", clearCache: "Borrar caché",
            cacheCleared: "Caché borrada", version: "Versión", about: "Acerca de", aboutBody: "Resultados en vivo, tablas, estadísticas y noticias. Scorely no recibe apuestas.",
            offlineTitle: "Sin conexión", offlineBody: "Revisa tu internet e inténtalo de nuevo.", retry: "Reintentar", cancel: "Cancelar")
        }
    }
}
