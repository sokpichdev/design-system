import DesignSystemSwiftUI
import SwiftUI

/// Catalog of every semantic token, plus the same sample screen in SwiftUI and UIKit.
///
/// Launch environment (used by scripts/screenshots.sh and handy in Xcode's scheme editor):
///   DS_TAB    = sample | colors | typography | layout | uikit
///   DS_SCHEME = light | dark
@main
struct CatalogApp: App {
    var body: some Scene {
        WindowGroup { RootView() }
    }
}

enum CatalogTab: String, CaseIterable {
    case sample, colors, typography, layout, uikit
}

struct RootView: View {
    @State private var tab: CatalogTab = CatalogTab(rawValue: ProcessInfo.processInfo.environment["DS_TAB"] ?? "") ?? .sample
    @State private var scheme: ColorScheme? = {
        switch ProcessInfo.processInfo.environment["DS_SCHEME"] {
        case "dark": .dark
        case "light": .light
        default: nil
        }
    }()
    @State private var typeSize: DynamicTypeSize = .large

    var body: some View {
        TabView(selection: $tab) {
            screen(SampleScreen(), title: "Sample").tag(CatalogTab.sample)
                .tabItem { Label("Sample", systemImage: "rectangle.stack") }
            screen(ColorsScreen(), title: "Colors").tag(CatalogTab.colors)
                .tabItem { Label("Colors", systemImage: "paintpalette") }
            screen(TypographyScreen(), title: "Typography").tag(CatalogTab.typography)
                .tabItem { Label("Type", systemImage: "textformat") }
            screen(LayoutScreen(), title: "Layout").tag(CatalogTab.layout)
                .tabItem { Label("Layout", systemImage: "square.grid.2x2") }
            NavigationStack {
                UIKitSampleScreen()
                    .ignoresSafeArea(edges: .bottom)
                    .navigationTitle("UIKit")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { toolbar }
            }
            .tag(CatalogTab.uikit)
            .tabItem { Label("UIKit", systemImage: "square.on.square") }
        }
        .tint(Color.ds.actionPrimaryDefault)
        .preferredColorScheme(scheme)
        .dynamicTypeSize(typeSize)
    }

    private func screen(_ content: some View, title: String) -> some View {
        NavigationStack {
            ScrollView { content }
                .background(Color.ds.bgPrimary)
                .navigationTitle(title)
                .toolbar { toolbar }
        }
    }

    @ToolbarContentBuilder private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Picker("Appearance", selection: $scheme) {
                    Text("System").tag(ColorScheme?.none)
                    Text("Light").tag(ColorScheme?.some(.light))
                    Text("Dark").tag(ColorScheme?.some(.dark))
                }
                Picker("Text size", selection: $typeSize) {
                    Text("Default").tag(DynamicTypeSize.large)
                    Text("XXX Large").tag(DynamicTypeSize.xxxLarge)
                    Text("Accessibility 3").tag(DynamicTypeSize.accessibility3)
                }
            } label: {
                Image(systemName: "slider.horizontal.3")
            }
        }
    }
}
