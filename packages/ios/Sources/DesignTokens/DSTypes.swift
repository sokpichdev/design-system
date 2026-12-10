//
//  DSTypes.swift
//  DesignTokens
//
//  Created by Sok Pich on 10/12/2026.
//

// Foundation only – no UIKit/SwiftUI here.
import Foundation

/// A named design token (e.g. `DSSpacing.md`). `name` is the dotted token path, `value` the raw value.
public protocol DSToken: Sendable, Hashable {
    associatedtype Value: Sendable & Hashable
    var name: String { get }
    var value: Value { get }
}

/// sRGB color stored as 0xRRGGBBAA.
public struct DSRGBA: Sendable, Hashable, CustomStringConvertible {
    public let rgba: UInt32

    public init(_ rgba: UInt32) { self.rgba = rgba }

    public var red: Double { Double((rgba >> 24) & 0xFF) / 255 }
    public var green: Double { Double((rgba >> 16) & 0xFF) / 255 }
    public var blue: Double { Double((rgba >> 8) & 0xFF) / 255 }
    public var alpha: Double { Double(rgba & 0xFF) / 255 }

    /// `#RRGGBBAA`
    public var hexString: String { String(format: "#%08X", rgba) }
    public var description: String { hexString }
}

/// A single drop shadow.
public struct DSShadowValue: Sendable, Hashable {
    public let color: DSRGBA
    public let x: CGFloat
    public let y: CGFloat
    public let blur: CGFloat
    public let spread: CGFloat

    public init(color: DSRGBA, x: CGFloat, y: CGFloat, blur: CGFloat, spread: CGFloat) {
        self.color = color
        self.x = x
        self.y = y
        self.blur = blur
        self.spread = spread
    }
}

/// Foundation-only mirror of `UIFont.TextStyle` / `Font.TextStyle`, used to pick the Dynamic Type curve.
public enum DSDynamicTypeStyle: String, Sendable, Hashable, CaseIterable {
    case largeTitle, title1, title2, title3, headline, subheadline, body, callout, footnote, caption1, caption2
}

/// Composite text style. `fontFamily == "System"` means the platform system font.
public struct DSTypographyValue: Sendable, Hashable {
    public static let systemFontFamily = "System"

    public let fontFamily: String
    /// Point size at the default Dynamic Type size (Large).
    public let fontSize: CGFloat
    /// CSS-style weight 100…900.
    public let fontWeight: Int
    /// Absolute line height in points at the default Dynamic Type size.
    public let lineHeight: CGFloat
    public let letterSpacing: CGFloat
    /// Dynamic Type curve used to scale this style.
    public let textStyle: DSDynamicTypeStyle

    public init(fontFamily: String, fontSize: CGFloat, fontWeight: Int, lineHeight: CGFloat, letterSpacing: CGFloat, textStyle: DSDynamicTypeStyle) {
        self.fontFamily = fontFamily
        self.fontSize = fontSize
        self.fontWeight = fontWeight
        self.lineHeight = lineHeight
        self.letterSpacing = letterSpacing
        self.textStyle = textStyle
    }

    public var usesSystemFont: Bool { fontFamily == Self.systemFontFamily }
}
