import DesignSystemSwiftUI
import SwiftUI

/// Every semantic color: name, light and dark swatches with hex values.
struct ColorsScreen: View {
    private var rows: [(name: String, light: DSRGBA, dark: DSRGBA)] {
        zip(DSColorTheme.light.allColors, DSColorTheme.dark.allColors).map { ($0.name, $0.value, $1.value) }
    }

    var body: some View {
        LazyVStack(alignment: .leading, spacing: DSSpacing.stackSm.value) {
            HStack {
                Spacer()
                Text("Light").frame(width: swatchWidth)
                Text("Dark").frame(width: swatchWidth)
            }
            .dsTextStyle(.caption)
            .foregroundStyle(Color.ds.textTertiary)

            ForEach(rows, id: \.name) { row in
                HStack(spacing: DSSpacing.inlineMd.value) {
                    Circle()
                        .fill(Color.ds.color(path(row.name)))
                        .frame(width: DSSize.iconMd.value, height: DSSize.iconMd.value)
                        .overlay(Circle().strokeBorder(Color.ds.borderDefault, lineWidth: DSBorderWidth.hairline.value))
                    Text(row.name)
                        .dsTextStyle(.bodySm)
                        .foregroundStyle(Color.ds.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Spacer(minLength: 0)
                    Swatch(value: row.light)
                    Swatch(value: row.dark)
                }
            }
        }
        .dsPadding(.horizontal, .screen)
        .dsPadding(.vertical, .md)
    }

    private let swatchWidth: CGFloat = 88

    /// Key path for the "current" dynamic swatch, looked up by name.
    private func path(_ name: String) -> KeyPath<DSColorTheme, DSRGBA> {
        let index = DSColorTheme.light.allColors.firstIndex { $0.name == name } ?? 0
        return \DSColorTheme.allColors[index].value
    }
}

private struct Swatch: View {
    let value: DSRGBA

    var body: some View {
        Text(hex)
            .font(.system(size: 10, weight: .medium, design: .monospaced))
            .foregroundStyle(isLight ? Color(DSCore.colorNeutral900) : Color(DSCore.colorWhite))
            .frame(width: 88, height: DSSize.buttonHeightSm.value)
            .background(Color(value))
            .overlay(
                RoundedRectangle(cornerRadius: DSRadius.sm.value)
                    .strokeBorder(Color.ds.borderDefault, lineWidth: DSBorderWidth.hairline.value)
            )
            .dsCornerRadius(.sm)
    }

    private var hex: String {
        let h = value.hexString
        return h.hasSuffix("FF") ? String(h.dropLast(2)) : h
    }

    /// Relative luminance check to keep the label readable on the swatch.
    private var isLight: Bool {
        0.2126 * value.red + 0.7152 * value.green + 0.0722 * value.blue > 0.5 || value.alpha < 0.5
    }
}
