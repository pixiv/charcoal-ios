import Charcoal
import SwiftUI

struct SpinnerMigrationView: View {
    // Charcoal
    @State private var isCharcoalPresented = false
    @State private var isCharcoalTransparentPresented = false

    // Standard API
    @State private var isProgressViewPresented = false
    @State private var isTransparentProgressViewPresented = false

    var body: some View {
        List {
            Section(MigrationSection.deprecated) {
                HStack {
                    Text("Inline")
                    Spacer()
                    CharcoalSpinner(spinnerSize: 48, transparentBackground: false)
                }
                Button("Overlay（2秒間表示）") {
                    show($isCharcoalPresented)
                }
                Button("Overlay transparentBackground（2秒間表示）") {
                    show($isCharcoalTransparentPresented)
                }
            }

            Section(MigrationSection.standard) {
                HStack {
                    Text("Inline")
                    Spacer()
                    ProgressView()
                        .controlSize(.large)
                }
                Button("Overlay（2秒間表示）") {
                    show($isProgressViewPresented)
                }
                Button("Overlay 背景なし（2秒間表示）") {
                    show($isTransparentProgressViewPresented)
                }
            }
        }
        .navigationTitle("Spinner")
        // Charcoal
        .charcoalSpinner(isPresenting: $isCharcoalPresented)
        .charcoalSpinner(isPresenting: $isCharcoalTransparentPresented, transparentBackground: true)
        // Standard API
        .overlay {
            if isProgressViewPresented {
                ProgressView()
                    .controlSize(.large)
                    .padding(24)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    // 背面のタップを無効化する（interactionPassthrough: false 相当）
                    .background(Color.white.opacity(0.01))
                    .ignoresSafeArea()
            }
        }
        .overlay {
            if isTransparentProgressViewPresented {
                ProgressView()
                    .controlSize(.large)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.white.opacity(0.01))
                    .ignoresSafeArea()
            }
        }
    }

    private func show(_ isPresented: Binding<Bool>) {
        isPresented.wrappedValue = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isPresented.wrappedValue = false
        }
    }
}
