//
//  DesignSystemSwiftUITests.swift
//  DesignSystemSwiftUITests
//
//  Created by Sok Pich on 10/12/2026.
//

import SwiftUI
import Testing
@testable import DesignSystemSwiftUI

@MainActor
@Suite("SwiftUI layer")
struct SwiftUILayerTests {
    @Test func dynamicColorResolvesPerScheme() throws {
        guard #available(iOS 17, macOS 14, *) else { return }
        var lightEnv = EnvironmentValues()
        lightEnv.colorScheme = .light
        var darkEnv = EnvironmentValues()
        darkEnv.colorScheme = .dark

        let color = Color.ds.bgPrimary
        let light = color.resolve(in: lightEnv)
        let dark = color.resolve(in: darkEnv)
        #expect(light != dark)
        #expect(abs(Double(light.red) - DSColorTheme.light.bgPrimary.red) < 0.01)
        #expect(abs(Double(dark.red) - DSColorTheme.dark.bgPrimary.red) < 0.01)
    }

    /// Changes only `actionPrimaryDefault`, which no other test reads through `.ds`. The UIKit test
    /// configures the identical palette, so parallel runs stay deterministic without a reset.
    @Test func configureChangesColorDs() {
        guard #available(iOS 17, macOS 14, *) else { return }
        let lightBrand = DSRGBA(0x7C3AEDFF), darkBrand = DSRGBA(0xA78BFAFF)
        DSColorTheme.configure(
            light: .light.with(actionPrimaryDefault: lightBrand),
            dark: .dark.with(actionPrimaryDefault: darkBrand)
        )
        var lightEnv = EnvironmentValues()
        lightEnv.colorScheme = .light
        var darkEnv = EnvironmentValues()
        darkEnv.colorScheme = .dark

        let light = Color.ds.actionPrimaryDefault.resolve(in: lightEnv)
        let dark = Color.ds.actionPrimaryDefault.resolve(in: darkEnv)
        #expect(abs(Double(light.red) - lightBrand.red) < 0.01)
        #expect(abs(Double(light.blue) - lightBrand.blue) < 0.01)
        #expect(abs(Double(dark.red) - darkBrand.red) < 0.01)
        // Untouched tokens keep the defaults.
        #expect(Color.ds.light.textPrimary == DSColorTheme.light.textPrimary)
    }

    @Test func customThemesCanBeInjected() {
        let colors = DSSwiftUIColors(light: .dark, dark: .dark)
        #expect(colors.light == DSColorTheme.dark)
    }

    @Test func edgeInsetsFromTokens() {
        let insets = EdgeInsets(dsVertical: .sm, horizontal: .screen)
        #expect(insets.top == DSSpacing.sm.value)
        #expect(insets.leading == DSSpacing.screen.value)
    }

    @Test func modifiersCompose() {
        // Compile-time API check: the public modifiers chain on any View.
        _ = Text("Hello")
            .dsTextStyle(.bodyMd)
            .foregroundStyle(Color.ds.textPrimary)
            .dsPadding(.md)
            .dsPadding(.horizontal, .screen)
            .background(Color.ds.bgSecondary)
            .dsCornerRadius(.card)
            .dsShadow(.sm)
            .dsMinTouchTarget()
    }

    @Test func naturalLineHeightIsPositive() {
        let h = DSFonts.naturalLineHeight(for: DSTypography.bodyMd.value, size: 16)
        #expect(h > 0 && h <= DSTypography.bodyMd.value.lineHeight)
    }
}
