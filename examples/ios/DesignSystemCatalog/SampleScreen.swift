import DesignSystemSwiftUI
import SwiftUI

/// A realistic screen built only from semantic tokens – no literal colors, sizes or fonts.
struct SampleScreen: View {
    @State private var email = ""

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.section.value) {
            VStack(alignment: .leading, spacing: DSSpacing.stackSm.value) {
                Text("Good morning, Dara")
                    .dsTextStyle(.titleLg)
                    .foregroundStyle(Color.ds.textPrimary)
                Text("Here's your account overview.")
                    .dsTextStyle(.bodyMd)
                    .foregroundStyle(Color.ds.textSecondary)
            }

            balanceCard

            VStack(spacing: DSSpacing.stackSm.value) {
                DSButton(title: "Send money", kind: .primary)
                HStack(spacing: DSSpacing.inlineMd.value) {
                    DSButton(title: "Statements", kind: .secondary)
                    DSButton(title: "Freeze card", kind: .danger)
                }
                DSButton(title: "Unavailable", kind: .primary, enabled: false)
            }

            VStack(spacing: DSSpacing.stackMd.value) {
                FeedbackBanner(icon: "checkmark.circle.fill", text: "Transfer completed", color: Color.ds.feedbackSuccess)
                FeedbackBanner(icon: "exclamationmark.triangle.fill", text: "Card expires next month", color: Color.ds.feedbackWarning)
                FeedbackBanner(icon: "xmark.octagon.fill", text: "Payment declined", color: Color.ds.feedbackError)
                FeedbackBanner(icon: "info.circle.fill", text: "New statement available", color: Color.ds.feedbackInfo)
            }

            VStack(alignment: .leading, spacing: DSSpacing.stackSm.value) {
                Text("Email").dsTextStyle(.label).foregroundStyle(Color.ds.textSecondary)
                TextField("name@example.com", text: $email)
                    .dsTextStyle(.bodyMd)
                    .foregroundStyle(Color.ds.textPrimary)
                    .dsPadding(.horizontal, .md)
                    .frame(minHeight: DSSize.buttonHeightMd.value)
                    .overlay(
                        RoundedRectangle(cornerRadius: DSRadius.control.value, style: .continuous)
                            .strokeBorder(Color.ds.borderDefault, lineWidth: DSBorderWidth.regular.value)
                    )
            }

            Text("Need help? Contact support")
                .dsTextStyle(.caption)
                .foregroundStyle(Color.ds.textTertiary)
                .frame(maxWidth: .infinity)
        }
        .dsPadding(.horizontal, .screen)
        .dsPadding(.vertical, .lg)
    }

    private var balanceCard: some View {
        VStack(alignment: .leading, spacing: DSSpacing.stackSm.value) {
            Text("Available balance").dsTextStyle(.label).foregroundStyle(Color.ds.textSecondary)
            Text("$12,480.50").dsTextStyle(.display).foregroundStyle(Color.ds.textPrimary)
            HStack(spacing: DSSpacing.inlineMd.value) {
                Image(systemName: "arrow.up.right")
                    .font(.system(size: DSSize.iconSm.value, weight: .semibold))
                Text("+2.4% this month").dsTextStyle(.bodySm)
            }
            .foregroundStyle(Color.ds.feedbackSuccess)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .dsPadding(.lg)
        .background(Color.ds.bgSecondary)
        .overlay(
            RoundedRectangle(cornerRadius: DSRadius.card.value, style: .continuous)
                .strokeBorder(Color.ds.borderSubtle, lineWidth: DSBorderWidth.hairline.value)
        )
        .dsCornerRadius(.card)
        .dsShadow(.md)
    }
}

/// Example component built on tokens. Real apps would keep components like this in a shared module.
struct DSButton: View {
    enum Kind { case primary, secondary, danger }
    let title: String
    let kind: Kind
    var enabled = true

    var body: some View {
        Button(title) {}
            .buttonStyle(DSButtonStyle(kind: kind))
            .disabled(!enabled)
    }
}

struct DSButtonStyle: ButtonStyle {
    let kind: DSButton.Kind
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .dsTextStyle(.label)
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity, minHeight: DSSize.buttonHeightMd.value)
            .background(background(pressed: configuration.isPressed))
            .dsCornerRadius(.control)
            .animation(.ds(.fast), value: configuration.isPressed)
    }

    private var foreground: Color {
        guard isEnabled else { return Color.ds.textDisabled }
        return kind == .secondary ? Color.ds.textPrimary : Color.ds.textOnAction
    }

    private func background(pressed: Bool) -> Color {
        switch kind {
        case .primary: !isEnabled ? Color.ds.actionPrimaryDisabled : pressed ? Color.ds.actionPrimaryPressed : Color.ds.actionPrimaryDefault
        case .secondary: !isEnabled ? Color.ds.actionSecondaryDisabled : pressed ? Color.ds.actionSecondaryPressed : Color.ds.actionSecondaryDefault
        case .danger: !isEnabled ? Color.ds.actionDangerDisabled : pressed ? Color.ds.actionDangerPressed : Color.ds.actionDangerDefault
        }
    }
}

struct FeedbackBanner: View {
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        HStack(spacing: DSSpacing.inlineMd.value) {
            Image(systemName: icon).font(.system(size: DSSize.iconMd.value))
            Text(text).dsTextStyle(.bodyMd).foregroundStyle(Color.ds.textPrimary)
            Spacer(minLength: 0)
        }
        .foregroundStyle(color)
        .dsPadding(.md)
        .background(Color.ds.bgSecondary)
        .overlay(alignment: .leading) {
            Rectangle().fill(color).frame(width: DSBorderWidth.strong.value * 2)
        }
        .dsCornerRadius(.control)
    }
}
