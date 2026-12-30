#!/usr/bin/env python3
"""Genera fastlane/metadata de Scorely iOS y comprueba los límites de App Store Connect."""
import os, sys

BASE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "fastlane/metadata")
CRED = os.path.expanduser("~/.credentials/scorely-app-review.txt")

ES_PRIV = "https://scorely.tv/privacidad/"
EN_PRIV = "https://scorely.tv/en-gb/privacy/"

DESC_ES = """Scorely te da los resultados en vivo de fútbol, básquet y más deportes, con los horarios en la hora de tu país.

Qué encuentras en Scorely:
• Marcadores en vivo que se actualizan solos cada 30 segundos.
• Partidos de hoy y próximos encuentros de cada competición.
• Tablas de posiciones de {ligas} y muchas más.
• Ficha de cada partido, cada equipo y cada jugador: forma reciente, plantilla, goleadores y resultados.
• Estadísticas de jugadores: goleadores, asistencias y tarjetas, actualizadas a diario con datos oficiales.
• Resultados de los últimos días y archivo por fecha y por competición.
• Noticias propias de fútbol y del resto de deportes, escritas para cada país.
• NBA, MLB, NHL, fútbol americano y MMA, además del fútbol.
• Pronósticos de la comunidad y ranking de tipsters, solo con puntos e insignias, sin dinero.

Hecha para el iPhone:
• Avisos de gol en tu iPhone: elige tus equipos y te avisamos del inicio, cada gol, las rojas y el final. Al tocar el aviso se abre el partido.
• Widget «Tus partidos de hoy» para la pantalla de inicio, en tres tamaños, con tus equipos primero y el marcador en vivo.
• Los enlaces de scorely.tv que te compartan se abren directamente en la app.
• Barra de pestañas para ir directo a Hoy, Resultados, Noticias y Ajustes.
• Selector de edición: {ediciones}. Cada edición tiene sus ligas y su hora local, y la puedes cambiar cuando quieras.
• Comparte cualquier partido con el menú de compartir del iPhone.
• Si te quedas sin conexión, la app te avisa y vuelve a cargar con un toque.
• Ajustes: edición, borrar caché, privacidad, contacto y versión.

La cuenta es opcional: sirve para guardar favoritos, hacer pronósticos y seguir tipsters. Todo lo demás se usa sin registrarse.

Scorely no acepta apuestas ni pagos y la app no enlaza a casas de apuestas. Contenido para mayores de 18 años."""

DESC_PT = """O Scorely traz resultados ao vivo de futebol, basquete e outros esportes, com os horários no fuso do seu país.

O que você encontra no Scorely:
• Placares ao vivo que se atualizam sozinhos a cada 30 segundos.
• Jogos de hoje e próximas partidas de cada competição.
• Tabelas de classificação do Brasileirão, Copa Libertadores, Copa Sul-Americana, Champions League, Premier League, LaLiga e muitas outras.
• Página de cada jogo, cada time e cada jogador: fase recente, elenco, artilheiros e resultados.
• Estatísticas de jogadores: gols, assistências e cartões, atualizadas diariamente com dados oficiais.
• Resultados dos últimos dias e arquivo por data e por competição.
• Notícias próprias de futebol e de outros esportes, escritas para cada país.
• NBA, MLB, NHL, futebol americano e MMA, além do futebol.
• Palpites da comunidade e ranking de tipsters, só com pontos e insígnias, sem dinheiro.

Feito para o iPhone:
• Alertas de gol no seu iPhone: escolha seus times e avisamos o início, cada gol, os vermelhos e o fim. Ao tocar no alerta, o jogo abre.
• Widget «Seus jogos de hoje» para a tela de início, em três tamanhos, com seus times primeiro e o placar ao vivo.
• Os links de scorely.tv que compartilharem com você abrem direto no app.
• Barra de abas para ir direto a Hoje, Resultados, Notícias e Ajustes.
• Seletor de edição: Brasil, Peru, México, Colômbia, Chile, Argentina, Espanha, Reino Unido e Estados Unidos. Cada edição tem suas ligas e seu horário local, e você pode trocar quando quiser.
• Compartilhe qualquer jogo pelo menu de compartilhamento do iPhone.
• Sem conexão, o app avisa e recarrega com um toque.
• Ajustes: edição, limpar cache, privacidade, contato e versão.

A conta é opcional: serve para salvar favoritos, fazer palpites e seguir tipsters. Todo o resto funciona sem cadastro.

O Scorely não aceita apostas nem pagamentos, e o app não leva a casas de apostas. Conteúdo para maiores de 18 anos."""

DESC_EN = """Scorely gives you live scores for {sport}, basketball and more, with kick-off times in your own time zone.

What you get in Scorely:
• Live scores that refresh by themselves every 30 seconds.
• Today's matches and upcoming fixtures for every competition.
• League tables for {ligas} and many more.
• A page for every match, team and player: recent form, squad, top scorers and results.
• Player stats: goals, assists and cards, updated daily from official data.
• Results from recent days with an archive by date and by competition.
• Our own {sport} and sports news, written for each country.
• NBA, MLB, NHL, American football and MMA as well as {sport}.
• Community predictions and a tipster ranking, with points and badges only, no money involved.

Built for iPhone:
• Goal alerts on your iPhone: pick your teams and we let you know at kick-off, on every goal, red card and at full time. Tap the alert to open the match.
• “Your matches today” Home Screen widget in three sizes, with your teams first and live scores.
• scorely.tv links shared with you open straight in the app.
• A tab bar that takes you straight to Today, Results, News and Settings.
• Edition picker: {ediciones}. Each edition has its own leagues and local time, and you can switch any time.
• Share any match with the iPhone share sheet.
• If you lose your connection, the app tells you and reloads with one tap.
• Settings: edition, clear cache, privacy, contact and version.

An account is optional: it lets you save favourites, make predictions and follow tipsters. Everything else works without signing up.

Scorely does not take bets or payments, and the app does not link to bookmakers. For users aged 18 and over."""

L = {
  "es-MX": dict(
    name="Scorely: Resultados en vivo",
    subtitle="Fútbol, tablas y estadísticas",
    keywords="marcador,goles,liga mx,partidos,hoy,pronósticos,tipsters,noticias,champions,libertadores,goleadores",
    description=DESC_ES.format(
        ligas="Liga MX, Liga 1, LaLiga, Premier League, Champions League, Copa Libertadores, Copa Sudamericana",
        ediciones="México, Perú, Colombia, Chile, Argentina, España, Brasil, Reino Unido y Estados Unidos"),
    promotional_text="Marcadores en vivo, tablas, estadísticas y noticias propias de tu país, con la hora local. Elige tu edición y sigue la Liga MX y el resto de ligas en un solo lugar.",
    release_notes="Scorely para iPhone: resultados en vivo, tablas y noticias por país, avisos de gol de tus equipos, widget «Tus partidos de hoy» y enlaces que se abren en la app.",
    support_url="https://scorely.tv/es-mx/sobre-scorely/#contacto",
    marketing_url="https://scorely.tv/es-mx/",
    privacy_url=ES_PRIV),
  "es-ES": dict(
    name="Scorely: Resultados en vivo",
    subtitle="Fútbol, tablas y estadísticas",
    keywords="marcador,goles,laliga,partidos,hoy,pronósticos,tipsters,noticias,champions,premier,goleadores",
    description=DESC_ES.format(
        ligas="LaLiga, Premier League, Champions League, Liga MX, Liga 1, Copa Libertadores, Copa Sudamericana",
        ediciones="España, México, Perú, Colombia, Chile, Argentina, Brasil, Reino Unido y Estados Unidos"),
    promotional_text="Marcadores en vivo, tablas, estadísticas y noticias propias de tu país, con la hora local. Elige tu edición y sigue LaLiga y el resto de ligas en un solo lugar.",
    release_notes="Scorely para iPhone: resultados en vivo, tablas y noticias por país, avisos de gol de tus equipos, widget «Tus partidos de hoy» y enlaces que se abren en la app.",
    support_url="https://scorely.tv/es-es/sobre-scorely/#contacto",
    marketing_url="https://scorely.tv/es-es/",
    privacy_url=ES_PRIV),
  "pt-BR": dict(
    name="Scorely: Placar ao vivo",
    subtitle="Futebol, tabelas e notícias",
    keywords="resultados,gols,brasileirão,jogos,hoje,palpites,tipsters,libertadores,champions,artilheiros",
    description=DESC_PT,
    promotional_text="Placares ao vivo, tabelas, estatísticas e notícias próprias do seu país, no seu horário. Escolha a edição e acompanhe o Brasileirão e outras ligas em um só lugar.",
    release_notes="Scorely para iPhone: placar ao vivo, tabelas e notícias por país, alertas de gol dos seus times, widget «Seus jogos de hoje» e links que abrem no app.",
    support_url="https://scorely.tv/pt-br/sobre-o-scorely/#contato",
    marketing_url="https://scorely.tv/pt-br/",
    privacy_url=ES_PRIV),  # TODO: no existe /pt-br/privacidade/ (404 el 11-oct)
  "en-US": dict(
    name="Scorely: Live Scores",
    subtitle="Soccer stats, tables & news",
    keywords="results,goals,mls,nfl,mlb,nhl,fixtures,today,predictions,tipsters,premier league,top scorers",
    description=DESC_EN.format(sport="soccer",
        ligas="the Premier League, LaLiga, Champions League, Liga MX, Copa Libertadores",
        ediciones="United States, United Kingdom, Spain, Mexico, Peru, Colombia, Chile, Argentina and Brazil"),
    promotional_text="Live scores, tables, stats and our own news for your country, in your local time. Pick your edition and follow soccer, NFL, NBA, MLB and NHL in one place.",
    release_notes="Scorely for iPhone: live scores, tables and news by country, goal alerts for your teams, a “Your matches today” widget and links that open in the app.",
    support_url="https://scorely.tv/en-us/about/#contact",
    marketing_url="https://scorely.tv/en-us/",
    privacy_url=EN_PRIV),
  "en-GB": dict(
    name="Scorely: Live Scores",
    subtitle="Football tables, stats & news",
    keywords="results,goals,premier league,fixtures,today,predictions,tipsters,champions league,top scorers,soccer",
    description=DESC_EN.format(sport="football",
        ligas="the Premier League, LaLiga, Champions League, Copa Libertadores, Liga MX",
        ediciones="United Kingdom, United States, Spain, Mexico, Peru, Colombia, Chile, Argentina and Brazil"),
    promotional_text="Live scores, tables, stats and our own news for your country, in your local time. Pick your edition and follow the Premier League and every other league in one place.",
    release_notes="Scorely for iPhone: live scores, tables and news by country, goal alerts for your teams, a “Your matches today” widget and links that open in the app.",
    support_url="https://scorely.tv/en-gb/about/#contact",
    marketing_url="https://scorely.tv/en-gb/",
    privacy_url=EN_PRIV),
}

LIMITS = dict(name=("chars", 30), subtitle=("chars", 30), keywords=("bytes", 100),
              promotional_text=("chars", 170), description=("chars", 4000), release_notes=("chars", 4000))

NOTES = """Scorely is a sports information app: live scores, fixtures, league tables, team and player statistics, and our own sports news for nine country editions (Peru, Mexico, Colombia, Chile, Argentina, Spain, Brazil, United Kingdom, United States).

No gambling: the app does not take bets, deposits or payments and has no real-money games. It does not link to bookmakers: inside the app, bookmaker banners, sponsored links and affiliate redirects (/ir/ paths) are hidden, and /ir/ navigation is blocked. Community predictions and the tipster ranking only award points and badges with no monetary value; they cannot be exchanged for money or prizes. Some match pages show odds and implied win probabilities as sports information only; they cannot be acted on in the app. The app is rated 18+.

Native features: goal alerts through Apple Push Notification service (UNUserNotificationCenter; users pick teams and alert types, tapping an alert opens the match), a WidgetKit Home Screen widget \"Your matches today\" (small, medium, large; also previewed in Settings > widget), Universal Links for scorely.tv, tab bar (Today, Results, News, Settings), native edition/country picker, native share sheet, offline screen with retry, pull to refresh, and a Settings screen (edition, clear cache, privacy policy, contact, version). Links to scorely.tv stay in the app; any other external link opens in Safari.

Account: optional. Every section can be used without signing in. Signing in lets users save favourites, make predictions and follow tipsters. A demo account is provided in the sign-in fields of this review form.

Account deletion: signed-in users can delete their account and all its data from inside the app: Account > Delete account.

Privacy policy: https://scorely.tv/en-gb/privacy/
"""

def w(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text.rstrip("\n") + "\n")

ok = True
for loc, d in L.items():
    for k, v in d.items():
        w(f"{BASE}/{loc}/{k}.txt", v)
        if k in LIMITS:
            kind, lim = LIMITS[k]
            n = len(v.encode("utf-8")) if kind == "bytes" else len(v)
            flag = "OK" if n <= lim else "PASA EL LÍMITE"
            ok &= n <= lim
            print(f"{loc:6} {k:17} {n:5} / {lim} {kind}  {flag}")
        if k == "keywords" and (", " in v or v.endswith(",")):
            print("  keywords con espacio tras coma"); ok = False

w(f"{BASE}/copyright.txt", "2026 Cool Cactus Media S.A.C.")
w(f"{BASE}/primary_category.txt", "SPORTS")
w(f"{BASE}/secondary_category.txt", "NEWS")
R = f"{BASE}/review_information"
w(f"{R}/first_name.txt", "TODO")
w(f"{R}/last_name.txt", "TODO")
w(f"{R}/email_address.txt", "contact@scorely.tv")
w(f"{R}/phone_number.txt", "TODO")
user = "TODO"
if os.path.exists(CRED):
    for line in open(CRED, encoding="utf-8"):
        if "=" in line or ":" in line:
            key, _, val = line.replace("=", ":", 1).partition(":")
            if key.strip().lower() in ("user", "usuario", "demo_user", "email", "correo", "login"):
                user = val.strip(); break
w(f"{R}/demo_user.txt", user)
w(f"{R}/demo_password.txt", "TODO")  # se rellena desde ~/.credentials/scorely-app-review.txt al subir; no se guarda en el repo
w(f"{R}/notes.txt", NOTES)
print("notes", len(NOTES), "/ 4000")
print("demo_user:", "TODO" if user == "TODO" else "leído del fichero")
sys.exit(0 if ok else 1)
