import Charcoal
import SwiftUI

struct BalloonMigrationView: View {
    // Charcoal
    @State private var isCharcoalPresented = false
    @State private var isCharcoalAutoDismissPresented = false

    // Standard API
    @State private var isPopoverPresented = false
    @State private var isAutoDismissPopoverPresented = false

    var body: some View {
        List {
            Section(MigrationSection.deprecated) {
                HStack {
                    Text("Balloon")
                    Spacer()
                    Button {
                        isCharcoalPresented.toggle()
                    } label: {
                        Image(charcoalIcon: .question24)
                    }
                    .charcoalBalloon(isPresenting: $isCharcoalPresented, text: "作品中の特定単語について")
                }

                HStack {
                    Text("Balloon (dismissAfter: 2)")
                    Spacer()
                    Button {
                        isCharcoalAutoDismissPresented.toggle()
                    } label: {
                        Image(charcoalIcon: .question24)
                    }
                    .charcoalBalloon(
                        isPresenting: $isCharcoalAutoDismissPresented,
                        text: "2秒後に閉じます",
                        dismissAfter: 2
                    )
                }
            }

            Section {
                if #available(iOS 16.4, *) {
                    HStack {
                        Text("popover")
                        Spacer()
                        Button {
                            isPopoverPresented = true
                        } label: {
                            Image(charcoalIcon: .question24)
                        }
                        .buttonStyle(.borderless)
                        .popover(isPresented: $isPopoverPresented, arrowEdge: .bottom) {
                            HStack(spacing: 8) {
                                Text("作品中の特定単語について")
                                    .charcoalTypography12Bold()
                            }
                            .padding(12)
                            .presentationCompactAdaptation(.popover)
                        }
                    }

                    HStack {
                        Text("popover (task で 2 秒後に閉じる)")
                        Spacer()
                        Button {
                            isAutoDismissPopoverPresented = true
                        } label: {
                            Image(charcoalIcon: .question24)
                        }
                        .buttonStyle(.borderless)
                        .popover(isPresented: $isAutoDismissPopoverPresented) {
                            Text("2秒後に閉じます")
                                .charcoalTypography12Bold()
                                .padding(12)
                                .presentationCompactAdaptation(.popover)
                                .task {
                                    try? await Task.sleep(nanoseconds: 2_000_000_000)
                                    isAutoDismissPopoverPresented = false
                                }
                        }
                    }
                } else {
                    UnavailableRow(requirement: "presentationCompactAdaptation は iOS 16.4")
                }
            } header: {
                Text(MigrationSection.standard)
            }
        }
        .navigationTitle("Balloon")
    }
}
