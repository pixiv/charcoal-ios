import Charcoal
import SwiftUI
#if canImport(TipKit)
    import TipKit
#endif

struct TooltipMigrationView: View {
    // Charcoal
    @State private var isCharcoalPresented = false

    // Standard API
    @State private var isPopoverPresented = false

    var body: some View {
        List {
            Section(MigrationSection.deprecated) {
                HStack {
                    Text("Tooltip")
                    Spacer()
                    Button {
                        isCharcoalPresented.toggle()
                    } label: {
                        Image(charcoalIcon: .question16)
                    }
                    .charcoalTooltip(isPresenting: $isCharcoalPresented, text: "Tooltip created by Charcoal")
                }
            }

            Section {
                if #available(iOS 17, *) {
                    TipKitRows()
                } else {
                    UnavailableRow(requirement: "TopKitが利用できるのはiOS 17から")
                }
            } header: {
                Text("\(MigrationSection.standard) - TipKit")
            } footer: {
                Text("TipKit は一度閉じたヒントを再表示しないため、タップのたびに新しい ID の Tip を作って表示しています。")
            }

            Section {
                if #available(iOS 16.4, *) {
                    HStack {
                        Text("popover")
                        Spacer()
                        Button {
                            isPopoverPresented = true
                        } label: {
                            Image(charcoalIcon: .question16)
                        }
                        .buttonStyle(.borderless)
                        .popover(isPresented: $isPopoverPresented) {
                            Text("Tooltip created by popover")
                                .charcoalTypography12Regular()
                                .padding(8)
                                .presentationCompactAdaptation(.popover)
                        }
                    }
                } else {
                    UnavailableRow(requirement: "presentationCompactAdaptation は iOS 16.4")
                }
            } header: {
                Text("\(MigrationSection.standard) - TipKit が使えない場合")
            } footer: {
                Text("iOS 17 未満をサポートする場合や、タップするたびに表示したい場合はこちらを使います。")
            }
        }
        .navigationTitle("Tooltip")
    }
}

#if canImport(TipKit)
    @available(iOS 17, *)
    private struct TipKitRows: View {
        /// nil の間は何も表示しない。タップのたびに新しい ID の Tip を入れて表示する
        @State private var repeatableTip: RepeatableTip = .init(customID: UUID().uuidString)

        init() {
            SampleTips.configureIfNeeded()
        }

        var body: some View {
            HStack {
                Text("TipKit")
                Spacer()
                Button {
                    // TipKit は一度閉じた Tip を再表示しないため、毎回新しい ID の Tip を作る
                    repeatableTip = RepeatableTip(customID: UUID().uuidString)
                } label: {
                    Image(charcoalIcon: .question16)
                }
                .buttonStyle(.borderless)
                .popoverTip(repeatableTip)
            }
        }
    }

    @available(iOS 17, *)
    enum SampleTips {
        @MainActor private static var isConfigured = false

        /// TipKit は `Tips.configure()` を呼ぶまで Tip を表示しないため、最初に一度だけ呼ぶ
        @MainActor static func configureIfNeeded() {
            guard !isConfigured else { return }
            isConfigured = true
            try? Tips.configure()
        }
    }

    @available(iOS 17, *)
    struct RepeatableTip: Tip {
        let customID: String
        var id: String { customID }

        var title: Text { Text("Tooltip by TipKit") }

        var options: [any TipOption] {
            IgnoresDisplayFrequency(true)
        }
    }
#endif
