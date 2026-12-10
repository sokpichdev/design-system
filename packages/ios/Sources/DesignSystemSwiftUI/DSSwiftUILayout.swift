//
//  DSSwiftUILayout.swift
//  DesignSystemSwiftUI
//
//  Created by Sok Pich on 10/12/2026.
//

import DesignSystemFonts
import DesignTokens
import SwiftUI

public extension View {
    /// Padding on all edges from a spacing token, e.g. `.dsPadding(.md)`.
    func dsPadding(_ spacing: DSSpacing) -> some View {
        padding(spacing.value)
    }

    /// Padding on specific edges, e.g. `.dsPadding(.horizontal, .screen)`.
    func dsPadding(_ edges: Edge.Set, _ spacing: DSSpacing) -> some View {
        padding(edges, spacing.value)
    }

    /// Clips to a continuous rounded rectangle, e.g. `.dsCornerRadius(.card)`.
    func dsCornerRadius(_ radius: DSRadius) -> some View {
        clipShape(RoundedRectangle(cornerRadius: radius.value, style: .continuous))
    }

    /// Drop shadow from an elevation token, e.g. `.dsShadow(.md)`.
    func dsShadow(_ elevation: DSElevation) -> some View {
        let s = elevation.value
        // SwiftUI radius ≈ CSS blur / 2. Spread is not supported by SwiftUI shadows.
        return shadow(color: Color(s.color), radius: s.blur / 2, x: s.x, y: s.y)
    }

    /// Ensures the minimum touch target (`size.touchTarget.min`).
    func dsMinTouchTarget() -> some View {
        frame(minWidth: DSSize.touchTargetMin.value, minHeight: DSSize.touchTargetMin.value)
    }
}

public extension EdgeInsets {
    init(ds all: DSSpacing) {
        self.init(top: all.value, leading: all.value, bottom: all.value, trailing: all.value)
    }

    init(dsVertical vertical: DSSpacing, horizontal: DSSpacing) {
        self.init(top: vertical.value, leading: horizontal.value, bottom: vertical.value, trailing: horizontal.value)
    }
}

public extension Animation {
    /// Ease-in-out animation using a duration token, e.g. `.ds(.normal)`.
    static func ds(_ duration: DSDuration) -> Animation {
        .easeInOut(duration: duration.value)
    }
}
