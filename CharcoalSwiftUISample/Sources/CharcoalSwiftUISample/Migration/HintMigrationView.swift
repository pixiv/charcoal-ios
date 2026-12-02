import Charcoal
import SwiftUI

struct HintMigrationView: View {
    @State private var isCharcoalHintPresented = true
    @State private var isStandardHintPresented = true

    var body: some View {
        List {
            Section(MigrationSection.deprecated) {
                CharcoalHint(text: "ヒントテキスト", isPresenting: .constant(true))

                CharcoalHint(
                    text: "ヒントテキスト",
                    maxWidth: .infinity,
                    isPresenting: $isCharcoalHintPresented,
                    alignment: .leading,
                    action: CharcoalAction(title: "閉じる") {
                        isCharcoalHintPresented = false
                    }
                )

                Button("Reset") { isCharcoalHintPresented = true }
            }

            Section(MigrationSection.standard) {
                HintView(text: "ヒントテキスト")

                if isStandardHintPresented {
                    HintView(text: "ヒントテキスト", actionTitle: "閉じる") {
                        isStandardHintPresented = false
                    }
                }

                Button("Reset") { isStandardHintPresented = true }
            }
        }
        .navigationTitle("Hints")
    }
}

/// マイグレーションガイドで紹介している `CharcoalHint` の代替実装
struct HintView: View {
    let text: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        HStack(spacing: 4) {
            Image(charcoalIcon: .info16)
            Text(text)
                .charcoalTypography14Regular()
                .charcoalOnSurfaceText1()
                .frame(maxWidth: .infinity, alignment: .leading)

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .charcoalPrimaryButton(size: .small)
            }
        }
        .padding(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
        .background(charcoalColor: .surface3)
        .cornerRadius(8)
    }
}
