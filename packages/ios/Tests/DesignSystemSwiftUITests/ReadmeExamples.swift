// Compile-checks the SwiftUI snippets in README.md. Keep in sync when the README changes.
import DesignSystemSwiftUI
import SwiftUI
import Testing

struct WelcomeCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.stackMd.value) {
            Text("Welcome back")
                .dsTextStyle(.titleLg)
                .foregroundStyle(Color.ds.textPrimary)
            Text("Here's what's new today.")
                .dsTextStyle(.bodyMd)
                .foregroundStyle(Color.ds.textSecondary)

            Button("Continue") {}
                .dsTextStyle(.label)
                .foregroundStyle(Color.ds.textOnAction)
                .frame(maxWidth: .infinity, minHeight: DSSize.buttonHeightMd.value)
                .background(Color.ds.actionPrimaryDefault)
                .dsCornerRadius(.control)
        }
        .dsPadding(.md)
        .background(Color.ds.bgSecondary)
        .dsCornerRadius(.card)
        .dsShadow(.sm)
        .dsPadding(.horizontal, .screen)
    }
}

@MainActor
@Test func readmeSwiftUIExamplesCompile() {
    _ = WelcomeCard().body
    _ = Font.ds(.label)
    _ = EdgeInsets(ds: .md)
    _ = EdgeInsets(dsVertical: .sm, horizontal: .screen)
    _ = Animation.ds(.normal)
    _ = Text("x").dsMinTouchTarget()
    #expect(DSSpacing.md.value == 16)
    _ = DSFonts.registerBundledFonts()
    _ = DSColorTheme.dark.bgPrimary
}
