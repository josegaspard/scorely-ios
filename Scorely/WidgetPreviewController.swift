import UIKit
import SwiftUI
import WidgetKit

/// Pantalla nativa «Tus partidos de hoy»: los mismos datos y diseño que el widget (pequeño, mediano y grande),
/// con instrucciones para añadirlo a la pantalla de inicio. Tocar un partido lo abre en la pestaña Hoy.
final class WidgetPreviewController: UIHostingController<WidgetPreviewScreen> {
    init(edition: Edition, onOpen: @escaping (URL) -> Void) {
        super.init(rootView: WidgetPreviewScreen(edition: edition.code, help: edition.t.widgetHelp, onOpen: onOpen))
        title = TodayStrings.for(edition.code).title
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) no se usa") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Brand.background
        WidgetCenter.shared.reloadAllTimelines()
    }
}

struct WidgetPreviewScreen: View {
    let edition: String
    let help: String
    let onOpen: (URL) -> Void
    @State private var data: TodayResponse?

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                HStack(spacing: 18) {
                    card(.small).frame(width: 158, height: 158)
                    VStack(alignment: .leading, spacing: 6) {
                        Image(systemName: "square.grid.2x2.fill").font(.system(size: 26)).foregroundColor(TodayColors.green)
                        Text(help).font(.system(size: 14)).foregroundColor(TodayColors.muted).fixedSize(horizontal: false, vertical: true)
                    }
                }
                card(.medium).frame(height: 170)
                card(.large).frame(height: 360)
            }
            .padding(16)
        }
        .background(Color(Brand.background).ignoresSafeArea())
        .environment(\.openURL, OpenURLAction { url in onOpen(url); return .handled })
        .onAppear { TodayAPI.fetch(edition: edition) { r in DispatchQueue.main.async { data = r ?? TodayResponse(loc: edition, day: "", updated: "", matches: []) } } }
    }

    private func card(_ size: TodaySize) -> some View {
        TodayView(data: data, size: size, edition: edition)
            .padding(14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(TodayColors.bg)
            .cornerRadius(22)
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.white.opacity(0.08)))
    }
}
