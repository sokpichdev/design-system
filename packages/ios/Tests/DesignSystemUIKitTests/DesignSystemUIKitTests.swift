//
//  DesignSystemUIKitTests.swift
//  DesignSystemUIKitTests
//
//  Created by Sok Pich on 10/12/2026.
//

import Testing

#if canImport(UIKit)
import UIKit
@testable import DesignSystemUIKit

@MainActor
@Suite("UIKit layer")
struct UIKitLayerTests {
    @Test func dynamicColorResolvesPerTrait() {
        let color = UIColor.ds.bgPrimary
        let light = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        let dark = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))
        #expect(light != dark)
        #expect(light == UIColor(DSColorTheme.light.bgPrimary))
    }

    /// Same palette as the SwiftUI test, so the shared configuration never conflicts; no reset needed.
    @Test func configureChangesUIColorDs() {
        let lightBrand = DSRGBA(0x7C3AEDFF), darkBrand = DSRGBA(0xA78BFAFF)
        DSColorTheme.configure(
            light: .light.with(actionPrimaryDefault: lightBrand),
            dark: .dark.with(actionPrimaryDefault: darkBrand)
        )
        let color = UIColor.ds.actionPrimaryDefault
        let light = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        let dark = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))
        #expect(light == UIColor(lightBrand))
        #expect(dark == UIColor(darkBrand))
    }

    @Test func fontScalesWithDynamicType() {
        let normal = UIFont.ds(.bodyMd, compatibleWith: UITraitCollection(preferredContentSizeCategory: .large))
        let big = UIFont.ds(.bodyMd, compatibleWith: UITraitCollection(preferredContentSizeCategory: .accessibilityExtraLarge))
        #expect(normal.pointSize == DSTypography.bodyMd.value.fontSize)
        #expect(big.pointSize > normal.pointSize)
    }

    @Test func spacingConstants() {
        #expect(CGFloat.ds(DSSpacing.md) == 16)
        #expect(UIEdgeInsets(ds: .sm).left == 8)
    }
}
#else
// UIKit is unavailable on macOS hosts; these tests run on iOS (Xcode / xcodebuild).
@Test func uikitTestsRequireIOS() {}
#endif
