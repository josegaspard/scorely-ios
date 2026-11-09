import SwiftUI

/// Vista de «Tus partidos de hoy»: la usa el widget (pequeño, mediano, grande) y la pantalla nativa de la app.
enum TodaySize { case small, medium, large
    var rows: Int { self == .small ? 2 : self == .medium ? 3 : 7 }
}

enum TodayColors {
    static let green = Color(red: 68 / 255, green: 185 / 255, blue: 53 / 255)
    static let bg = Color.black
    static let surface = Color(red: 8 / 255, green: 20 / 255, blue: 9 / 255)
    static let muted = Color(red: 0.75, green: 0.77, blue: 0.75)
    static let live = Color(red: 243 / 255, green: 61 / 255, blue: 37 / 255)
}

struct TodayView: View {
    let data: TodayResponse?
    let size: TodaySize
    let edition: String
    var linkRows = true

    private var t: TodayStrings { TodayStrings.for(edition) }
    private static let hour: DateFormatter = { let f = DateFormatter(); f.dateFormat = "HH:mm"; return f }()

    var body: some View {
        VStack(alignment: .leading, spacing: size == .small ? 6 : 8) {
            HStack(spacing: 6) {
                Text("SCORELY").font(.system(size: 11, weight: .heavy)).foregroundColor(TodayColors.green)
                if size != .small { Text(t.title).font(.system(size: 12, weight: .semibold)).foregroundColor(.white).lineLimit(1) }
                Spacer(minLength: 0)
                if data?.hasLive == true { liveBadge }
            }
            let list = Array((data?.matches ?? []).prefix(size.rows))
            if list.isEmpty {
                Text(data == nil ? "…" : t.empty).font(.system(size: 13)).foregroundColor(TodayColors.muted).frame(maxHeight: .infinity, alignment: .center)
            } else {
                ForEach(list, id: \.uid) { m in
                    if linkRows, size != .small, let u = m.appURL { Link(destination: u) { row(m) } } else { row(m) }
                }
            }
            Spacer(minLength: 0)
        }
    }

    private var liveBadge: some View {
        HStack(spacing: 3) {
            Circle().fill(TodayColors.live).frame(width: 6, height: 6)
            Text(t.live.uppercased()).font(.system(size: 9, weight: .bold)).foregroundColor(TodayColors.live)
        }
    }

    private func row(_ m: TodayMatch) -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                team(m.home.name, fav: m.fav)
                team(m.away.name, fav: false)
            }
            Spacer(minLength: 4)
            if m.state == "pre" {
                Text(m.kickoff.map { Self.hour.string(from: $0) } ?? "").font(.system(size: 13, weight: .semibold).monospacedDigit()).foregroundColor(TodayColors.muted)
            } else {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(m.home.score ?? "-"); Text(m.away.score ?? "-")
                }
                .font(.system(size: 13, weight: .bold).monospacedDigit())
                .foregroundColor(m.state == "in" ? TodayColors.green : .white)
            }
            if size != .small {
                Text(m.state == "in" ? (m.clock.isEmpty ? t.live : m.clock) : m.state == "post" ? t.final : m.league)
                    .font(.system(size: 10, weight: .medium)).foregroundColor(m.state == "in" ? TodayColors.live : TodayColors.muted)
                    .lineLimit(1).frame(width: 64, alignment: .trailing)
            }
        }
        .padding(.vertical, size == .small ? 2 : 4)
        .padding(.horizontal, size == .small ? 0 : 8)
        .background(size == .small ? Color.clear : TodayColors.surface)
        .cornerRadius(4)
    }

    private func team(_ name: String, fav: Bool) -> some View {
        HStack(spacing: 3) {
            if fav { Image(systemName: "star.fill").font(.system(size: 8)).foregroundColor(TodayColors.green) }
            Text(name).font(.system(size: size == .small ? 12 : 13, weight: .semibold)).foregroundColor(.white).lineLimit(1)
        }
    }
}
