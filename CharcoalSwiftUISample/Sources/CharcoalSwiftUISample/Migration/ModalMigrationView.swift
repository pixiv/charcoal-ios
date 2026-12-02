import Charcoal
import SwiftUI

struct ModalMigrationView: View {
    // Charcoal
    @State private var isCharcoalCenterPresented = false
    @State private var isCharcoalBottomSheetPresented = false

    // Standard API
    @State private var isFullScreenCoverPresented = false
    @State private var isOverFullScreenPresented = false
    @State private var isSheetPresented = false

    var body: some View {
        List {
            Section(MigrationSection.deprecated) {
                Button("Center") { isCharcoalCenterPresented = true }
                Button("BottomSheet") { isCharcoalBottomSheetPresented = true }
            }

            Section {
                if #available(iOS 16.4, *) {
                    Button("Center (fullScreenCover)") {
                        // fullScreenCover のスライドアニメーションを無効にし、コンテンツ側でフェードさせる
                        var transaction = Transaction()
                        transaction.disablesAnimations = true
                        withTransaction(transaction) {
                            isFullScreenCoverPresented = true
                        }
                    }
                } else {
                    // iOS 16.4 未満は presentationBackground が使えないため、UIKit の overFullScreen で表示する
                    Button("Center (overFullScreen)") {
                        isOverFullScreenPresented = true
                    }
                }

                if #available(iOS 16, *) {
                    Button("BottomSheet (sheet)") { isSheetPresented = true }
                } else {
                    UnavailableRow(requirement: "BottomSheet (sheet) は iOS 16")
                }
            } header: {
                Text(MigrationSection.standard)
            }
        }
        .navigationTitle("Modal")
        // Charcoal
        .charcoalModal(
            title: "Center",
            isPresented: $isCharcoalCenterPresented,
            actions: {
                Button {
                    isCharcoalCenterPresented = false
                } label: {
                    Text("OK").frame(maxWidth: .infinity)
                }
                .charcoalPrimaryButton(size: .medium)
            }
        ) {
            Text("Hello This is a center dialog")
                .charcoalTypography14Regular()
        }
        .charcoalModal(
            title: "BottomSheet",
            style: .bottomSheet,
            isPresented: $isCharcoalBottomSheetPresented,
            actions: {
                Button {
                    isCharcoalBottomSheetPresented = false
                } label: {
                    Text("OK").frame(maxWidth: .infinity)
                }
                .charcoalPrimaryButton(size: .medium)
            }
        ) {
            Text("Hello This is a bottom sheet")
                .charcoalTypography14Regular()
        }
        // Standard API
        .fullScreenCover(isPresented: $isFullScreenCoverPresented) {
            CenterDialog(isPresented: $isFullScreenCoverPresented)
        }
        .background(
            OverFullScreenPresenter(isPresented: $isOverFullScreenPresented) {
                CenterDialog(isPresented: $isOverFullScreenPresented)
            }
        )
        .sheet(isPresented: $isSheetPresented) {
            if #available(iOS 16, *) {
                VStack(spacing: 16) {
                    Text("BottomSheet").charcoalTypography20Bold()
                    Text("Hello This is a bottom sheet").charcoalTypography14Regular()
                    Button {
                        isSheetPresented = false
                    } label: {
                        Text("OK").frame(maxWidth: .infinity)
                    }
                    .charcoalPrimaryButton(size: .medium)
                }
                .padding(24)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
            }
        }
    }
}

private struct CenterDialog: View {
    @Binding var isPresented: Bool
    @State private var isVisible = false

    var body: some View {
        if #available(iOS 16.4, *) {
            dialog.presentationBackground(.clear)
        } else {
            // overFullScreen で表示する場合は、UIHostingController 側で背景を透明にしている
            dialog
        }
    }

    private var dialog: some View {
        VStack(spacing: 16) {
            Text("Center").charcoalTypography20Bold()
            Text("Hello This is a center dialog").charcoalTypography14Regular()
            Button {
                dismiss()
            } label: {
                Text("OK").frame(maxWidth: .infinity)
            }
            .charcoalPrimaryButton(size: .medium)
        }
        .padding(24)
        .frame(maxWidth: 440)
        .background(charcoalColor: .background1)
        .cornerRadius(24)
        .padding(16)
        .scaleEffect(isVisible ? 1 : 1.05)
        .opacity(isVisible ? 1 : 0)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.opacity(isVisible ? 0.6 : 0).ignoresSafeArea())
        .onAppear {
            withAnimation(.easeInOut(duration: 0.25)) { isVisible = true }
        }
    }

    private func dismiss() {
        withAnimation(.easeInOut(duration: 0.25)) {
            isVisible = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) {
                isPresented = false
            }
        }
    }
}

/// iOS 16.4 未満で、背景を透過したモーダルを表示する
///
/// `fullScreenCover` は表示後に背面のビューを外すため、背景を透明にしても下の画面が見えない。
/// UIKit の `overFullScreen` は背面のビューを残すので、UIHostingController の背景を透明にすれば下の画面が透けて見える。
/// フェードは `CenterDialog` 側で行うため、表示・非表示はアニメーションなしで行う。
private struct OverFullScreenPresenter<Content: View>: UIViewControllerRepresentable {
    @Binding var isPresented: Bool
    @ViewBuilder let content: () -> Content

    func makeUIViewController(context _: Context) -> UIViewController {
        UIViewController()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context _: Context) {
        if isPresented, uiViewController.presentedViewController == nil {
            let hostingController = UIHostingController(rootView: content())
            hostingController.view.backgroundColor = .clear
            hostingController.modalPresentationStyle = .overFullScreen
            uiViewController.present(hostingController, animated: false)
        } else if !isPresented, uiViewController.presentedViewController != nil {
            uiViewController.dismiss(animated: false)
        }
    }
}
