// Compile-checks the UIKit snippets in README.md (iOS only). Keep in sync when the README changes.
#if canImport(UIKit)
import DesignSystemUIKit
import Testing
import UIKit

@MainActor
@Test func readmeUIKitExamplesCompile() {
    let title = UILabel()
    title.text = "Welcome back"
    title.dsApply(.titleLg)
    title.textColor = UIColor.ds.textPrimary
    title.numberOfLines = 0

    let stack = UIStackView(arrangedSubviews: [title])
    stack.axis = .vertical
    stack.spacing = .ds(.stackMd)
    stack.directionalLayoutMargins = NSDirectionalEdgeInsets(ds: .md)
    stack.isLayoutMarginsRelativeArrangement = true

    let card = UIView()
    card.backgroundColor = UIColor.ds.bgSecondary
    card.dsCornerRadius(.card)
    card.dsShadow(.sm)

    var config = UIButton.Configuration.filled()
    config.title = "Continue"
    config.baseBackgroundColor = UIColor.ds.actionPrimaryDefault
    config.baseForegroundColor = UIColor.ds.textOnAction
    config.dsTitleStyle(.label)

    // Table entries
    _ = UIFont.ds(.bodyMd)
    _ = DSTypography.bodyMd.attributes(color: .ds.textPrimary)
    let spacing: CGFloat = .ds(.md)
    let icon: CGFloat = .dsSize(.iconMd)
    let radius: CGFloat = .dsRadius(.card)
    _ = UIEdgeInsets(ds: .md)
    _ = NSDirectionalEdgeInsets(dsVertical: .sm, horizontal: .screen)
    #expect(spacing == 16 && icon == 24 && radius == 12)
    #expect(stack.spacing == 12)
}
#endif
