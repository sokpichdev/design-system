//
//  DSSwiftUITypography.swift
//  DesignSystemSwiftUI
//
//  Created by Sok Pich on 10/12/2026.
//

import DesignSystemFonts
import DesignTokens
import SwiftUI

extension DSDynamicTypeStyle {
    var swiftUI: Font.TextStyle {
        switch self {
        case .largeTitle: .largeTitle
        case .title1: .title
        case .title2: .title2
        case .title3: .title3
        case .headline: .headline
        case .subheadline: .subheadline
        case .body: .body
        case .callout: .callout
        case .footnote: .footnote
        case .caption1: .caption
        case .caption2: .caption2
        }
    }
}

extension Font.Weight {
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

public extension Font {
    /// Font for a typography token at an explicit point size (no automatic scaling).
    /// Prefer `.dsTextStyle(_:)`, which also applies Dynamic Type, line height and tracking.
    static func ds(_ token: DSTypography, size: CGFloat? = nil) -> Font {
        let style = token.value
        let size = size ?? style.fontSize
        if let name = DSFonts.postScriptName(family: style.fontFamily, weight: style.fontWeight) {
            return .custom(name, fixedSize: size)
        }
        return .system(size: size, weight: Font.Weight(dsWeight: style.fontWeight))
    }
}

/// Applies a typography token: font, Dynamic Type scaling, line height and letter spacing.
public struct DSTextStyleModifier: ViewModifier {
    private let token: DSTypography
    @ScaledMetric private var scale: CGFloat

    public init(_ token: DSTypography) {
        self.token = token
        _scale = ScaledMetric(wrappedValue: 1, relativeTo: token.value.textStyle.swiftUI)
    }

    @ViewBuilder
    public func body(content: Content) -> some View {
        let style = token.value
        let size = style.fontSize * scale
        let lineSpacing = max(0, style.lineHeight * scale - DSFonts.naturalLineHeight(for: style, size: size))
        let base = content
            .font(.ds(token, size: size))
            .lineSpacing(lineSpacing)
        if #available(iOS 16, macOS 13, *) {
            base.tracking(style.letterSpacing)
        } else {
            base
        }
    }
}

public extension View {
    /// Applies a design-system text style, e.g. `.dsTextStyle(.bodyMd)`. Scales with Dynamic Type.
    func dsTextStyle(_ token: DSTypography) -> some View {
        modifier(DSTextStyleModifier(token))
    }
}
