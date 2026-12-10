import DesignSystemSwiftUI
import SwiftUI

/// Every typography token rendered with `.dsTextStyle`, with its specs. Try the Text size menu.
struct TypographyScreen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.lg.value) {
            ForEach(DSTypography.allCases, id: \.name) { token in
                VStack(alignment: .leading, spacing: DSSpacing.xs.value) {
                    Text("The quick brown fox")
                        .dsTextStyle(token)
                        .foregroundStyle(Color.ds.textPrimary)
                    Text(spec(token))
                        .dsTextStyle(.caption)
                        .foregroundStyle(Color.ds.textTertiary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .dsPadding(.horizontal, .screen)
        .dsPadding(.vertical, .md)
    }

    private func spec(_ token: DSTypography) -> String {
        let v = token.value
        let name = token.name.replacingOccurrences(of: "typography.", with: "")
        return "\(name) · \(Int(v.fontSize))/\(Int(v.lineHeight)) · w\(v.fontWeight) · \(v.textStyle.rawValue)"
    }
}
