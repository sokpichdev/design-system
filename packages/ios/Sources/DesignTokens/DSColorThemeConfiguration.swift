//
//  DSColorThemeConfiguration.swift
//  DesignTokens
//

import Foundation

/// App-wide color palette used by `Color.ds` (SwiftUI) and `UIColor.ds` (UIKit).
///
/// By default these are the built-in `.light` / `.dark` themes. Apps with their own brand colors call
/// ``DSColorTheme/configure(light:dark:)`` once at launch, before any UI is created:
///
/// ```swift
/// DSColorTheme.configure(
///     light: .light.with(actionPrimaryDefault: DSRGBA(0x7C3AEDFF)),
///     dark: .dark.with(actionPrimaryDefault: DSRGBA(0xA78BFAFF))
/// )
/// ```
public extension DSColorTheme {
    /// Replaces the palette returned by `Color.ds` / `UIColor.ds` for the whole app.
    ///
    /// Call it once at launch, before any UI is created. Colors created earlier keep the values they had.
    static func configure(light: DSColorTheme, dark: DSColorTheme) {
        DSColorThemeStore.shared.set(light: light, dark: dark)
    }

    /// Restores the built-in `.light` / `.dark` palette.
    static func resetConfiguration() {
        configure(light: .light, dark: .dark)
    }

    /// The light theme currently used by `Color.ds` / `UIColor.ds`.
    static var configuredLight: DSColorTheme { DSColorThemeStore.shared.get().light }

    /// The dark theme currently used by `Color.ds` / `UIColor.ds`.
    static var configuredDark: DSColorTheme { DSColorThemeStore.shared.get().dark }

    /// Both configured themes, read together.
    static var configured: (light: DSColorTheme, dark: DSColorTheme) { DSColorThemeStore.shared.get() }
}

/// Lock-protected storage so configuration is safe from any thread under Swift 6 strict concurrency.
final class DSColorThemeStore: @unchecked Sendable {
    static let shared = DSColorThemeStore()

    private let lock = NSLock()
    private var light: DSColorTheme = .light
    private var dark: DSColorTheme = .dark

    func get() -> (light: DSColorTheme, dark: DSColorTheme) {
        lock.lock()
        defer { lock.unlock() }
        return (light, dark)
    }

    func set(light: DSColorTheme, dark: DSColorTheme) {
        lock.lock()
        defer { lock.unlock() }
        self.light = light
        self.dark = dark
    }
}
