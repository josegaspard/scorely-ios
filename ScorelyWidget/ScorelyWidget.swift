import WidgetKit
import SwiftUI

/// Widget «Tus partidos de hoy»: lee https://scorely.tv/api/app/hoy con la edición y los equipos que guardó la app.
struct TodayEntry: TimelineEntry {
    let date: Date
    let data: TodayResponse?
    let edition: String
}

struct TodayProvider: TimelineProvider {
    func placeholder(in context: Context) -> TodayEntry { TodayEntry(date: Date(), data: .sample, edition: AppGroup.edition) }

    func getSnapshot(in context: Context, completion: @escaping (TodayEntry) -> Void) {
        if context.isPreview { return completion(placeholder(in: context)) }
        TodayAPI.fetch { completion(TodayEntry(date: Date(), data: $0 ?? .sample, edition: AppGroup.edition)) }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TodayEntry>) -> Void) {
        TodayAPI.fetch { data in
            // con partidos en vivo se pide otra vez a los 5 min; si no, a los 15 (WidgetKit decide el momento exacto)
            let next = Date().addingTimeInterval(data?.hasLive == true ? 300 : 900)
            completion(Timeline(entries: [TodayEntry(date: Date(), data: data, edition: AppGroup.edition)], policy: .after(next)))
        }
    }
}

struct TodayWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: TodayEntry

    private var size: TodaySize { family == .systemSmall ? .small : family == .systemLarge ? .large : .medium }

    var body: some View {
        let v = TodayView(data: entry.data, size: size, edition: entry.edition)
            .widgetURL(URL(string: "scorely://\(entry.edition)/"))
        if #available(iOS 17.0, *) {
            v.containerBackground(TodayColors.bg, for: .widget)
        } else {
            v.padding(12).background(TodayColors.bg)
        }
    }
}

struct TodayWidget: Widget {
    var body: some WidgetConfiguration {
        let t = TodayStrings.for(AppGroup.edition)
        return StaticConfiguration(kind: "ScorelyHoy", provider: TodayProvider()) { TodayWidgetView(entry: $0) }
            .configurationDisplayName(t.widgetName)
            .description(t.widgetDesc)
            .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

@main
struct ScorelyWidgets: WidgetBundle {
    var body: some Widget { TodayWidget() }
}
