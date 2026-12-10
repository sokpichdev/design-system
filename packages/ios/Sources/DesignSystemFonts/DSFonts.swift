//
//  DSFonts.swift
//  DesignSystemFonts
//
//  Created by Sok Pich on 10/12/2026.
//

import CoreText
import DesignTokens
import Foundation

/// Bundled custom fonts.
///
/// Drop `.ttf` / `.otf` files into `packages/ios/Sources/DesignSystemFonts/Resources/Fonts`, set
/// `core.font.family.*` to the family name, rebuild tokens, and call `DSFonts.registerBundledFonts()`
/// once at launch. While the family is `"System"`, the platform system font is used and nothing needs registering.
public enum DSFonts {
    /// Registers every font file shipped in the package (process-wide, idempotent, thread-safe).
    /// - Returns: URLs of the font files that were registered.
    @discardableResult
    public static func registerBundledFonts() -> [URL] { registered }

    private static let registered: [URL] = {
        let urls = ["ttf", "otf"].flatMap {
            Bundle.module.urls(forResourcesWithExtension: $0, subdirectory: "Fonts") ?? []
        }
        for url in urls {
            // Ignore "already registered" errors so the call stays idempotent across modules.
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
        return urls
    }()

    /// PostScript name for a custom family + weight, following the `<Family>-<Weight>` convention
    /// (e.g. `Inter-SemiBold`). Returns `nil` for the system font.
    public static func postScriptName(family: String, weight: Int) -> String? {
        guard family != DSTypographyValue.systemFontFamily else { return nil }
        let suffix: String
        switch weight {
        case ..<150: suffix = "Thin"
        case ..<250: suffix = "ExtraLight"
        case ..<350: suffix = "Light"
        case ..<450: suffix = "Regular"
        case ..<550: suffix = "Medium"
        case ..<650: suffix = "SemiBold"
        case ..<750: suffix = "Bold"
        case ..<850: suffix = "ExtraBold"
        default: suffix = "Black"
        }
        return "\(family)-\(suffix)"
    }

    /// Natural line height (ascent + descent + leading) of the font a style resolves to at `size`.
    /// Used to translate absolute token line heights into platform line spacing.
    public static func naturalLineHeight(for style: DSTypographyValue, size: CGFloat) -> CGFloat {
        let font: CTFont
        if let name = postScriptName(family: style.fontFamily, weight: style.fontWeight) {
            font = CTFontCreateWithName(name as CFString, size, nil)
        } else {
            font = CTFontCreateUIFontForLanguage(.system, size, nil) ?? CTFontCreateWithName("Helvetica" as CFString, size, nil)
        }
        return CTFontGetAscent(font) + CTFontGetDescent(font) + CTFontGetLeading(font)
    }
}
