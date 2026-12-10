//
//  DSUIKitColors.swift
//  DesignSystemUIKit
//
//  Created by Sok Pich on 10/12/2026.
//

@_exported import DesignTokens
@_exported import DesignSystemFonts

#if canImport(UIKit)
import UIKit

/// Semantic colors for UIKit. Each accessor (generated, see `Generated/`) returns a dynamic `UIColor`
/// resolved through the trait collection, so light/dark switches automatically.
///
/// ```swift
/// label.textColor = UIColor.ds.textPrimary
/// ```
public struct DSUIKitColors: Sendable {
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
    public static var standard: DSUIKitColors {
        let themes = DSColorTheme.configured
        return DSUIKitColors(light: themes.light, dark: themes.dark)
    }

    /// Dynamic color for any `DSColorTheme` key path.
    public func color(_ keyPath: KeyPath<DSColorTheme, DSRGBA>) -> UIColor {
        let light = light[keyPath: keyPath]
        let dark = dark[keyPath: keyPath]
        return UIColor { traits in
            UIColor(traits.userInterfaceStyle == .dark ? dark : light)
        }
    }
}

public extension UIColor {
    static var ds: DSUIKitColors { .standard }

    /// Static color from a raw token value.
    convenience init(_ rgba: DSRGBA) {
        self.init(red: rgba.red, green: rgba.green, blue: rgba.blue, alpha: rgba.alpha)
    }
}
#endif
