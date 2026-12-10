//
//  DSUIKitTypography.swift
//  DesignSystemUIKit
//
//  Created by Sok Pich on 10/12/2026.
//

#if canImport(UIKit)
import DesignSystemFonts
import DesignTokens
import UIKit

extension DSDynamicTypeStyle {
    var uiKit: UIFont.TextStyle {
        switch self {
        case .largeTitle: .largeTitle
        case .title1: .title1
        case .title2: .title2
        case .title3: .title3
        case .headline: .headline
        case .subheadline: .subheadline
        case .body: .body
        case .callout: .callout
        case .footnote: .footnote
        case .caption1: .caption1
        case .caption2: .caption2
        }
    }
}

extension UIFont.Weight {
    init(dsWeight w: Int) {
        switch w {
        case ..<150: self = .ultraLight
        case ..<250: self = .thin
        case ..<350: self = .light
        case ..<450: self = .regular
        case ..<550: self = .medium
        case ..<650: self = .semibold
        case ..<750: self = .bold
        case ..<850: self = .heavy
        default: self = .black
        }
    }
}

public extension UIFont {
    /// Unscaled font for a typography token (size as defined in tokens).
    static func dsBase(_ token: DSTypography) -> UIFont {
        let style = token.value
        if let name = DSFonts.postScriptName(family: style.fontFamily, weight: style.fontWeight),
           let font = UIFont(name: name, size: style.fontSize) {
            return font
        }
        return .systemFont(ofSize: style.fontSize, weight: UIFont.Weight(dsWeight: style.fontWeight))
    }

    /// Dynamic Type–scaled font for a typography token, via `UIFontMetrics`.
    /// Set `adjustsFontForContentSizeCategory = true` on the label (or use `UILabel.dsApply(_:)`).
    static func ds(_ token: DSTypography, compatibleWith traits: UITraitCollection? = nil) -> UIFont {
        UIFontMetrics(forTextStyle: token.value.textStyle.uiKit)
            .scaledFont(for: dsBase(token), compatibleWith: traits)
    }
}

public extension DSTypography {
    /// Scaled line height in points for the given traits.
    func scaledLineHeight(compatibleWith traits: UITraitCollection? = nil) -> CGFloat {
        UIFontMetrics(forTextStyle: value.textStyle.uiKit).scaledValue(for: value.lineHeight, compatibleWith: traits)
    }

    /// Attributes (font, line height, kerning) for `NSAttributedString`.
    func attributes(color: UIColor? = nil, compatibleWith traits: UITraitCollection? = nil) -> [NSAttributedString.Key: Any] {
        let font = UIFont.ds(self, compatibleWith: traits)
        let paragraph = NSMutableParagraphStyle()
        let lineHeight = scaledLineHeight(compatibleWith: traits)
        paragraph.minimumLineHeight = lineHeight
        paragraph.maximumLineHeight = lineHeight
        var attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .paragraphStyle: paragraph,
            .kern: value.letterSpacing,
            // Center glyphs vertically inside the fixed line height.
            .baselineOffset: (lineHeight - font.lineHeight) / 4,
        ]
        if let color { attrs[.foregroundColor] = color }
        return attrs
    }
}

public extension UILabel {
    /// Applies a typography token and enables Dynamic Type updates.
    func dsApply(_ token: DSTypography) {
        font = .ds(token)
        adjustsFontForContentSizeCategory = true
    }
}

public extension UIButton.Configuration {
    /// Applies a typography token to the configuration's title (Dynamic Type aware).
    mutating func dsTitleStyle(_ token: DSTypography) {
        titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var out = incoming
            out.font = UIFont.ds(token)
            return out
        }
    }
}
#endif
