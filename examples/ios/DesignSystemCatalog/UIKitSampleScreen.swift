import DesignSystemUIKit
import SwiftUI
import UIKit

/// SwiftUI wrapper so the UIKit screen can live in the catalog's TabView.
struct UIKitSampleScreen: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIKitSampleViewController { UIKitSampleViewController() }
    func updateUIViewController(_ controller: UIKitSampleViewController, context: Context) {}
}

/// The sample screen again, in plain UIKit, using only DesignSystemUIKit APIs.
final class UIKitSampleViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.ds.bgPrimary

        let title = label("Good morning, Dara", .titleLg, UIColor.ds.textPrimary)
        let subtitle = label("Here's your account overview.", .bodyMd, UIColor.ds.textSecondary)

        let header = UIStackView(arrangedSubviews: [title, subtitle])
        header.axis = .vertical
        header.spacing = .ds(.stackSm)

        let content = UIStackView(arrangedSubviews: [
            header,
            balanceCard(),
            banner(icon: "checkmark.circle.fill", text: "Transfer completed", color: UIColor.ds.feedbackSuccess),
            banner(icon: "xmark.octagon.fill", text: "Payment declined", color: UIColor.ds.feedbackError),
            button("Send money", background: UIColor.ds.actionPrimaryDefault, foreground: UIColor.ds.textOnAction),
            button("View statements", background: UIColor.ds.actionSecondaryDefault, foreground: UIColor.ds.textPrimary),
        ])
        content.axis = .vertical
        content.spacing = .ds(.stackMd)
        content.setCustomSpacing(.ds(.section), after: header)
        content.isLayoutMarginsRelativeArrangement = true
        content.directionalLayoutMargins = NSDirectionalEdgeInsets(dsVertical: .lg, horizontal: .screen)

        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        content.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        scroll.addSubview(content)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            content.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            content.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            content.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            content.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
        ])
    }

    private func label(_ text: String, _ style: DSTypography, _ color: UIColor) -> UILabel {
        let l = UILabel()
        l.text = text
        l.dsApply(style)
        l.textColor = color
        l.numberOfLines = 0
        return l
    }

    private func balanceCard() -> UIView {
        let caption = label("Available balance", .label, UIColor.ds.textSecondary)
        let amount = label("$12,480.50", .display, UIColor.ds.textPrimary)
        let trend = label("+2.4% this month", .bodySm, UIColor.ds.feedbackSuccess)
        let stack = UIStackView(arrangedSubviews: [caption, amount, trend])
        stack.axis = .vertical
        stack.spacing = .ds(.stackSm)
        stack.isLayoutMarginsRelativeArrangement = true
        stack.directionalLayoutMargins = NSDirectionalEdgeInsets(ds: .lg)

        let card = UIView()
        card.backgroundColor = UIColor.ds.bgSecondary
        card.dsCornerRadius(.card)
        card.dsShadow(.md)
        card.layer.borderWidth = DSBorderWidth.hairline.value
        card.layer.borderColor = UIColor.ds.borderSubtle.resolvedColor(with: traitCollection).cgColor
        pin(stack, in: card)
        return card
    }

    private func banner(icon: String, text: String, color: UIColor) -> UIView {
        let image = UIImageView(image: UIImage(systemName: icon))
        image.tintColor = color
        image.preferredSymbolConfiguration = .init(pointSize: DSSize.iconMd.value * 0.8)
        image.setContentHuggingPriority(.required, for: .horizontal)
        let row = UIStackView(arrangedSubviews: [image, label(text, .bodyMd, UIColor.ds.textPrimary)])
        row.spacing = .ds(.inlineMd)
        row.alignment = .center
        row.isLayoutMarginsRelativeArrangement = true
        row.directionalLayoutMargins = NSDirectionalEdgeInsets(ds: .md)
        let box = UIView()
        box.backgroundColor = UIColor.ds.bgSecondary
        box.dsCornerRadius(.control)
        pin(row, in: box)
        return box
    }

    private func button(_ title: String, background: UIColor, foreground: UIColor) -> UIButton {
        var config = UIButton.Configuration.filled()
        config.title = title
        config.baseBackgroundColor = background
        config.baseForegroundColor = foreground
        config.background.cornerRadius = .dsRadius(.control)
        config.cornerStyle = .fixed
        config.dsTitleStyle(.label)
        let button = UIButton(configuration: config)
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: DSSize.buttonHeightMd.value).isActive = true
        return button
    }

    private func pin(_ child: UIView, in parent: UIView) {
        child.translatesAutoresizingMaskIntoConstraints = false
        parent.addSubview(child)
        NSLayoutConstraint.activate([
            child.topAnchor.constraint(equalTo: parent.topAnchor),
            child.leadingAnchor.constraint(equalTo: parent.leadingAnchor),
            child.trailingAnchor.constraint(equalTo: parent.trailingAnchor),
            child.bottomAnchor.constraint(equalTo: parent.bottomAnchor),
        ])
    }
}
