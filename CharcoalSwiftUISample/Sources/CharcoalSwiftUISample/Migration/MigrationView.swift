import Charcoal
import SwiftUI

/// 廃止予定のコンポーネントと、移行先の標準 API の挙動を比較する画面の一覧
public struct MigrationView: View {
    public init() {}

    public var body: some View {
        List {
            Section {
                NavigationLink(destination: ModalMigrationView().charcoalOverlayContainer()) {
                    Text("Modal")
                }
                NavigationLink(destination: HintMigrationView()) {
                    Text("Hints")
                }
                NavigationLink(destination: BalloonMigrationView().charcoalOverlayContainer()) {
                    Text("Balloon")
                }
                NavigationLink(destination: TooltipMigrationView().charcoalOverlayContainer()) {
                    Text("Tooltip")
                }
                NavigationLink(destination: SpinnerMigrationView()) {
                    Text("Spinner")
                }
                NavigationLink(destination: TextFieldMigrationView()) {
                    Text("TextField")
                }
            } footer: {
                Text("各画面で、廃止予定の Charcoal コンポーネントと移行先の標準 API を並べて比較できます。")
            }
        }
        .navigationTitle("Migration")
    }
}

/// 比較画面で共通して使うセクションヘッダー
enum MigrationSection {
    static let deprecated = "Charcoal (Deprecated)"
    static let standard = "Standard API"
}

/// 指定した iOS バージョン未満で表示する注記
struct UnavailableRow: View {
    let requirement: String

    var body: some View {
        Text("\(requirement) 以上で確認できます")
            .foregroundColor(.secondary)
    }
}
