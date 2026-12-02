import Charcoal
import SwiftUI

struct TextFieldMigrationView: View {
    @State private var charcoalText = ""
    @State private var standardText = ""
    @State private var plainText = ""

    private let limit = 10

    var body: some View {
        List {
            Section(MigrationSection.deprecated) {
                TextField("ニックネームを入力", text: $charcoalText)
                    .charcoalTextField(
                        label: .constant("ニックネーム"),
                        countLabel: .constant("\(charcoalText.count)/\(limit)"),
                        assistiveText: .constant(charcoalText.count > limit ? "\(limit)文字以内で入力してください" : ""),
                        hasError: .constant(charcoalText.count > limit)
                    )
                    .padding(.vertical, 8)
            }

            Section(MigrationSection.standard) {
                ProfileNameField(name: $standardText, limit: limit)
                    .padding(.vertical, 8)
            }

            Section {
                TextField("ニックネームを入力", text: $plainText)
                    .textFieldStyle(.roundedBorder)
            } header: {
                Text("\(MigrationSection.standard) - roundedBorder")
            }
        }
        .navigationTitle("TextField")
    }
}

/// マイグレーションガイドで紹介している `charcoalTextField` の代替実装
private struct ProfileNameField: View {
    @Binding var name: String
    let limit: Int

    private var hasError: Bool { name.count > limit }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ニックネーム")
                .charcoalTypography14Regular()
                .charcoalOnSurfaceText1()

            HStack(spacing: 10) {
                TextField("ニックネームを入力", text: $name)
                    .charcoalTypography14Regular(isSingleLine: true)
                Text("\(name.count)/\(limit)")
                    .charcoalTypography14Regular(isSingleLine: true)
                    .foregroundStyle(charcoalColor: hasError ? .assertive : .text3)
            }
            .padding(EdgeInsets(top: 10, leading: 8, bottom: 10, trailing: 8))
            .background(charcoalColor: .surface3)
            .cornerRadius(4)

            if hasError {
                Text("\(limit)文字以内で入力してください")
                    .charcoalTypography14Regular()
                    .foregroundStyle(charcoalColor: .assertive)
            }
        }
    }
}
