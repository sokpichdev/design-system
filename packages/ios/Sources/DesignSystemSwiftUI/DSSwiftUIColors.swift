//
//  DSSwiftUIColors.swift
//  DesignSystemSwiftUI
//
//  Created by Sok Pich on 10/12/2026.
//

@_exported import DesignTokens
@_exported import DesignSystemFonts
import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Semantic colors for SwiftUI. Each accessor (generated, see `Generated/`) returns a dynamic `Color`
/// that resolves to the light or dark theme value automatically.
///
/// ```swift
/// Text("Hello").foregroundStyle(Color.ds.textPrimary)
/// ```
public struct DSSwiftUIColors: Sendable {
    public let light: DSColorTheme
    public let dark: DSColorTheme

    /// Colors for a specific pair of themes. To change what `.ds` returns app-wide, use
    /// `DSColorTheme.configure(light:dark:)` instead.
    public init(light: DSColorTheme = .light, dark: DSColorTheme = .dark) {
        self.light = light
        self.dark = dark
    }

    /// The app-wide palette behind `.ds`: the built-in themes, or whatever was passed to
    /// `DSColorTheme.configure(light:dark:)`.
    public static var standard: DSSwiftUIColors {
        let themes = DSColorTheme.configured
        return DSSwiftUIColors(light: themes.light, dark: themes.dark)
    }

    /// Dynamic color for any `DSColorTheme` key path.
    public func color(_ keyPath: KeyPath<DSColorTheme, DSRGBA>) -> Color {
        Color(dsLight: light[keyPath: keyPath], dark: dark[keyPath: keyPath])
    }
}

public extension Color {
    static var ds: DSSwiftUIColors { .standard }

    /// Static color from a raw token value.
    init(_ rgba: DSRGBA) {
        self.init(.sRGB, red: rgba.red, green: rgba.green, blue: rgba.blue, opacity: rgba.alpha)
    }

    /// Color that switches between two raw values with the color scheme.
    init(dsLight light: DSRGBA, dark: DSRGBA) {
        #if canImport(UIKit)
        self.init(uiColor: UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: v.red, green: v.green, blue: v.blue, alpha: v.alpha)
        })
        #elseif canImport(AppKit)
        self.init(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            let v = isDark ? dark : light
            return NSColor(srgbRed: v.red, green: v.green, blue: v.blue, alpha: v.alpha)
        })
        #else
        self.init(light)
        #endif
    }
}
