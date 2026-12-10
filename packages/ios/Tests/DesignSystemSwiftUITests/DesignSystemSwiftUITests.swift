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
