//
//  DesignTokensTests.swift
//  DesignTokensTests
//
//  Created by Sok Pich on 10/12/2026.
//

import Foundation
import Testing
@testable import DesignTokens

@Suite("Semantic tokens resolve core references")
struct ResolutionTests {
    @Test func spacingResolvesFromCore() {
        #expect(DSSpacing.md.value == DSCore.space16)
        #expect(DSSpacing.md.value == 16)
        #expect(DSSpacing.md.name == "spacing.md")
    }

    @Test func colorResolvesFromCore() {
        #expect(DSColorTheme.light.actionPrimaryDefault == DSCore.colorBlue600)
        #expect(DSColorTheme.light.textPrimary == DSCore.colorNeutral900)
        #expect(DSColorTheme.dark.textPrimary == DSCore.colorNeutral50)
    }

    @Test func typographyResolvesFromCore() {
        let body = DSTypography.bodyMd.value
        #expect(body.fontSize == DSCore.fontSize300)
        #expect(body.lineHeight == DSCore.fontLineHeight300)
        #expect(body.fontWeight == DSCore.fontWeightRegular)
        #expect(body.textStyle == .body)
    }

    @Test func touchTargetIsAtLeast44() {
        #expect(DSSize.touchTargetMin.value >= 44)
    }

    @Test func spacingIsOn4ptGrid() {
        for token in DSSpacing.allCases where token != .xxs {
            #expect(token.value.truncatingRemainder(dividingBy: 4) == 0, "\(token.name) = \(token.value)")
        }
    }

    @Test func tokenNamesAreUnique() {
        let names = DSSpacing.allCases.map(\.name) + DSTypography.allCases.map(\.name)
        #expect(Set(names).count == names.count)
    }
}

@Suite("Themes")
struct ThemeTests {
    @Test func darkDiffersWhereExpected() {
        #expect(DSColorTheme.light.bgPrimary != DSColorTheme.dark.bgPrimary)
        #expect(DSColorTheme.light.textPrimary != DSColorTheme.dark.textPrimary)
        #expect(DSColorTheme.light.borderDefault != DSColorTheme.dark.borderDefault)
    }

    @Test func brandActionColorIsSharedAcrossThemes() {
        #expect(DSColorTheme.light.actionPrimaryDefault == DSColorTheme.dark.actionPrimaryDefault)
    }

    @Test func allColorsListsEveryColorInOrder() {
        let light = DSColorTheme.light.allColors
        #expect(light.first?.name == "bgPrimary")
        #expect(light.first?.value == DSColorTheme.light.bgPrimary)
        #expect(Set(light.map(\.name)).count == light.count)
        #expect(light.map(\.name) == DSColorTheme.dark.allColors.map(\.name))
    }

    @Test func allThemesRegistered() {
        #expect(Set(DSColorTheme.all.keys) == ["light", "dark"])
    }

    @Test func rgbaComponents() {
        let c = DSRGBA(0x2563EBFF)
        #expect(c.hexString == "#2563EBFF")
        #expect(abs(c.red - 0x25 / 255.0) < 0.0001)
        #expect(c.alpha == 1)
    }
}

@Suite("Custom palettes")
struct CustomPaletteTests {
    @Test func withReplacesOnlyGivenColors() {
        let brand = DSRGBA(0x7C3AEDFF)
        let theme = DSColorTheme.light.with(name: "brand-light", actionPrimaryDefault: brand)
        #expect(theme.name == "brand-light")
        #expect(theme.actionPrimaryDefault == brand)
        let changed = zip(theme.allColors, DSColorTheme.light.allColors).filter { $0.value != $1.value }
        #expect(changed.map(\.0.name) == ["actionPrimaryDefault"])
    }

    @Test func withNoArgumentsIsIdentity() {
        #expect(DSColorTheme.dark.with() == DSColorTheme.dark)
    }

    // Uses a private store so it never races with UI-layer tests that configure the shared palette.
    @Test func storeDefaultsAndUpdates() {
        let store = DSColorThemeStore()
        #expect(store.get().light == .light)
        #expect(store.get().dark == .dark)
        let custom = DSColorTheme.light.with(name: "custom")
        store.set(light: custom, dark: .dark)
        #expect(store.get().light == custom)
    }
}

@Suite("WCAG AA contrast (4.5:1 for text)")
struct ContrastTests {
    static func luminance(_ c: DSRGBA) -> Double {
        func ch(_ v: Double) -> Double { v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4) }
        return 0.2126 * ch(c.red) + 0.7152 * ch(c.green) + 0.0722 * ch(c.blue)
    }

    static func ratio(_ a: DSRGBA, _ b: DSRGBA) -> Double {
        let (l1, l2) = (luminance(a), luminance(b))
        return (max(l1, l2) + 0.05) / (min(l1, l2) + 0.05)
    }

    static var pairs: [(String, KeyPath<DSColorTheme, DSRGBA>, KeyPath<DSColorTheme, DSRGBA>)] { [
        ("text.primary on bg.primary", \.textPrimary, \.bgPrimary),
        ("text.secondary on bg.primary", \.textSecondary, \.bgPrimary),
        ("text.primary on bg.secondary", \.textPrimary, \.bgSecondary),
        ("text.link on bg.primary", \.textLink, \.bgPrimary),
        ("text.onAction on action.primary", \.textOnAction, \.actionPrimaryDefault),
        ("text.onAction on action.danger", \.textOnAction, \.actionDangerDefault),
        ("text.primary on action.secondary", \.textPrimary, \.actionSecondaryDefault),
        ("feedback.success on bg.primary", \.feedbackSuccess, \.bgPrimary),
        ("feedback.warning on bg.primary", \.feedbackWarning, \.bgPrimary),
        ("feedback.error on bg.primary", \.feedbackError, \.bgPrimary),
        ("feedback.info on bg.primary", \.feedbackInfo, \.bgPrimary),
    ] }

    @Test(arguments: ["light", "dark"])
    func textPairsMeetAA(themeName: String) throws {
        let theme = try #require(DSColorTheme.all[themeName])
        for (label, fg, bg) in Self.pairs {
            let r = Self.ratio(theme[keyPath: fg], theme[keyPath: bg])
            #expect(r >= 4.5, "\(themeName): \(label) = \(String(format: "%.2f", r)):1")
        }
    }
}
