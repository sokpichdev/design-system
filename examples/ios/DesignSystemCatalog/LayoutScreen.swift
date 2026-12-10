import DesignSystemSwiftUI
import SwiftUI

/// Spacing, radius, elevation and size tokens, drawn to scale.
struct LayoutScreen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.section.value) {
            section("Spacing") {
                ForEach(DSSpacing.allCases, id: \.name) { token in
                    HStack(spacing: DSSpacing.inlineMd.value) {
                        label(token.name, token.value)
                        RoundedRectangle(cornerRadius: DSRadius.xs.value)
                            .fill(Color.ds.actionPrimaryDefault)
                            .frame(width: max(token.value, 1), height: DSSize.iconSm.value)
                        Spacer(minLength: 0)
                    }
                }
            }

            section("Radius") {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 88), spacing: DSSpacing.md.value)], spacing: DSSpacing.md.value) {
                    ForEach(DSRadius.allCases, id: \.name) { token in
                        VStack(spacing: DSSpacing.xs.value) {
                            RoundedRectangle(cornerRadius: min(token.value, 32), style: .continuous)
                                .fill(Color.ds.bgTertiary)
                                .overlay(
                                    RoundedRectangle(cornerRadius: min(token.value, 32), style: .continuous)
                                        .strokeBorder(Color.ds.borderStrong, lineWidth: DSBorderWidth.regular.value)
                                )
                                .frame(width: 64, height: 64)
                            label(token.name, token.value)
                        }
                    }
                }
            }

            section("Elevation") {
                HStack(spacing: DSSpacing.md.value) {
                    ForEach(DSElevation.allCases, id: \.name) { token in
                        VStack(spacing: DSSpacing.xs.value) {
                            RoundedRectangle(cornerRadius: DSRadius.card.value, style: .continuous)
                                .fill(Color.ds.bgPrimary)
                                .frame(height: 64)
                                .dsShadow(token)
                            Text(short(token.name)).dsTextStyle(.caption).foregroundStyle(Color.ds.textSecondary)
                        }
                    }
                }
                .dsPadding(.vertical, .sm)
            }

            section("Size") {
                ForEach(DSSize.allCases, id: \.name) { token in
                    HStack(spacing: DSSpacing.inlineMd.value) {
                        label(token.name, token.value)
                        RoundedRectangle(cornerRadius: DSRadius.sm.value)
                            .strokeBorder(Color.ds.borderFocus, lineWidth: DSBorderWidth.regular.value)
                            .frame(width: token.value, height: token.value)
                        Spacer(minLength: 0)
                    }
                }
            }
        }
        .dsPadding(.horizontal, .screen)
        .dsPadding(.vertical, .md)
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: DSSpacing.stackMd.value) {
            Text(title).dsTextStyle(.titleSm).foregroundStyle(Color.ds.textPrimary)
            content()
        }
    }

    private func label(_ name: String, _ value: CGFloat) -> some View {
        Text("\(short(name)) · \(Int(value))")
            .dsTextStyle(.caption)
            .foregroundStyle(Color.ds.textSecondary)
            .frame(width: 120, alignment: .leading)
    }

    private func short(_ name: String) -> String {
        String(name.split(separator: ".", maxSplits: 1).last ?? Substring(name))
    }
}
