//
//  DSUIKitLayout.swift
//  DesignSystemUIKit
//
//  Created by Sok Pich on 10/12/2026.
//

#if canImport(UIKit)
import DesignSystemFonts
import DesignTokens
import UIKit

public extension CGFloat {
    /// Spacing constant, e.g. `stack.spacing = .ds(.md)`.
    static func ds(_ spacing: DSSpacing) -> CGFloat { spacing.value }
    /// Size constant, e.g. `.dsSize(.iconMd)`.
    static func dsSize(_ size: DSSize) -> CGFloat { size.value }
    /// Radius constant, e.g. `layer.cornerRadius = .dsRadius(.card)`.
    static func dsRadius(_ radius: DSRadius) -> CGFloat { radius.value }
}

public extension UIEdgeInsets {
    init(ds all: DSSpacing) {
        self.init(top: all.value, left: all.value, bottom: all.value, right: all.value)
    }

    init(dsVertical vertical: DSSpacing, horizontal: DSSpacing) {
        self.init(top: vertical.value, left: horizontal.value, bottom: vertical.value, right: horizontal.value)
    }
}

public extension NSDirectionalEdgeInsets {
    init(ds all: DSSpacing) {
        self.init(top: all.value, leading: all.value, bottom: all.value, trailing: all.value)
    }

    init(dsVertical vertical: DSSpacing, horizontal: DSSpacing) {
        self.init(top: vertical.value, leading: horizontal.value, bottom: vertical.value, trailing: horizontal.value)
    }
}

public extension UIView {
    func dsCornerRadius(_ radius: DSRadius) {
        layer.cornerRadius = radius.value
        layer.cornerCurve = .continuous
    }

    func dsShadow(_ elevation: DSElevation) {
        let s = elevation.value
        layer.shadowColor = UIColor(DSRGBA(s.color.rgba | 0xFF)).cgColor
        layer.shadowOpacity = Float(s.color.alpha)
        layer.shadowOffset = CGSize(width: s.x, height: s.y)
        layer.shadowRadius = s.blur / 2
    }
}
#endif
