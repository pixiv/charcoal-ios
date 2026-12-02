import Charcoal
import UIKit
#if canImport(TipKit)
    import TipKit
#endif

final class TooltipMigrationViewController: ComparisonViewController {
    private var favoriteButton: UIButton?
    private var inlineTipContainer: UIView?
    private var tipObservationTasks: [Task<Void, Never>] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        let icon = CharcoalAsset.Images.question16.image

        addHeader(SectionTitle.deprecated)
        addRow(title: "Tooltip", buttonImage: icon) { [weak self] sender in
            CharcoalTooltip.show(text: "Tooltip created by Charcoal", anchorView: sender, on: self?.view)
        }

        addHeader("\(SectionTitle.standard) - TipKit")
        if #available(iOS 17, *) {
            favoriteButton = addRow(title: "TipUIPopoverViewController（タップで invalidate）", buttonImage: UIImage(systemName: "heart")) { _ in
                FavoriteTip().invalidate(reason: .actionPerformed)
            }
            let container = UIStackView()
            container.axis = .vertical
            addContent(container)
            inlineTipContainer = container
            addNote("TipKit は一度閉じたヒントを再表示しません。このサンプルではアプリの起動ごとに表示状態をリセットしています。")
        } else {
            addNote("TipKit は iOS 17 以上で確認できます。")
        }

        addHeader("\(SectionTitle.standard) - TipKit が使えない場合")
        addRow(title: "popover", buttonImage: icon) { [weak self] sender in
            self?.showPopover(text: "Tooltip created by popover", anchorView: sender)
        }
        addNote("iOS 17 未満をサポートする場合や、タップするたびに表示したい場合はこちらを使います。")
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if #available(iOS 17, *) {
            startObservingTips()
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        tipObservationTasks.forEach { $0.cancel() }
        tipObservationTasks = []
    }

    private func showPopover(text: String, anchorView: UIView) {
        let tooltip = PopoverBalloonViewController(text: text)
        tooltip.modalPresentationStyle = .popover
        tooltip.popoverPresentationController?.sourceView = anchorView
        tooltip.popoverPresentationController?.sourceRect = anchorView.bounds
        tooltip.popoverPresentationController?.delegate = self
        present(tooltip, animated: true)
    }
}

extension TooltipMigrationViewController: UIPopoverPresentationControllerDelegate {
    func adaptivePresentationStyle(
        for _: UIPresentationController,
        traitCollection _: UITraitCollection
    ) -> UIModalPresentationStyle {
        .none
    }
}

#if canImport(TipKit)
    @available(iOS 17, *)
    struct FavoriteTip: Tip {
        var title: Text { Text("お気に入りに追加") }
        var message: Text? { Text("あとで見返したい作品を保存できます") }
        var image: Image? { Image(systemName: "heart") }
    }

    @available(iOS 17, *)
    struct InlineTip: Tip {
        var title: Text { Text("インライン表示") }
        var message: Text? { Text("TipUIView を使うと、画面の中にヒントを表示できます") }
    }

    @available(iOS 17, *)
    enum SampleTips {
        private static var isConfigured = false

        /// サンプルでは比較しやすいように、起動ごとに表示状態をリセットしてから設定する
        static func configureIfNeeded() {
            guard !isConfigured else { return }
            isConfigured = true
            try? Tips.resetDatastore()
            try? Tips.configure()
        }
    }

    @available(iOS 17, *)
    private extension TooltipMigrationViewController {
        func startObservingTips() {
            SampleTips.configureIfNeeded()

            let favoriteTip = FavoriteTip()
            let popoverTask = Task { @MainActor [weak self] in
                for await shouldDisplay in favoriteTip.shouldDisplayUpdates {
                    guard let self, let favoriteButton = self.favoriteButton else { return }
                    if shouldDisplay {
                        let popover = TipUIPopoverViewController(favoriteTip, sourceItem: favoriteButton)
                        self.present(popover, animated: true)
                    } else if self.presentedViewController is TipUIPopoverViewController {
                        self.dismiss(animated: true)
                    }
                }
            }

            let inlineTip = InlineTip()
            let inlineTask = Task { @MainActor [weak self] in
                for await shouldDisplay in inlineTip.shouldDisplayUpdates {
                    guard let self, let container = self.inlineTipContainer else { return }
                    container.subviews.forEach { $0.removeFromSuperview() }
                    if shouldDisplay {
                        (container as? UIStackView)?.addArrangedSubview(TipUIView(inlineTip))
                    }
                }
            }

            tipObservationTasks = [popoverTask, inlineTask]
        }
    }
#endif
