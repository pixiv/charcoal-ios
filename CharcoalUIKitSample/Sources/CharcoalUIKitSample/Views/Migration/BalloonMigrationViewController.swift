import Charcoal
import UIKit

final class BalloonMigrationViewController: ComparisonViewController {
    override func viewDidLoad() {
        super.viewDidLoad()

        let icon = CharcoalAsset.Images.question24.image

        addHeader(SectionTitle.deprecated)
        addRow(title: "Balloon", buttonImage: icon) { [weak self] sender in
            CharcoalBalloon.show(text: "作品中の特定単語について", anchorView: sender, on: self?.view)
        }
        addRow(title: "Balloon（複数行）", buttonImage: icon) { [weak self] sender in
            CharcoalBalloon.show(
                text: "作品中の特定単語について、単語変換をして読めるようになりました",
                anchorView: sender,
                on: self?.view
            )
        }

        addHeader(SectionTitle.standard)
        addRow(title: "popover", buttonImage: icon) { [weak self] sender in
            self?.showPopover(text: "作品中の特定単語について", anchorView: sender)
        }
        addRow(title: "popover（複数行）", buttonImage: icon) { [weak self] sender in
            self?.showPopover(text: "作品中の特定単語について、単語変換をして読めるようになりました", anchorView: sender)
        }
        addNote("UIPopoverPresentationControllerDelegate で .none を返すと、iPhone でもシートではなく吹き出しとして表示されます。")
    }

    private func showPopover(text: String, anchorView: UIView) {
        let balloon = PopoverBalloonViewController(text: text)
        balloon.modalPresentationStyle = .popover

        if let popover = balloon.popoverPresentationController {
            popover.sourceView = anchorView
            popover.sourceRect = anchorView.bounds
            popover.permittedArrowDirections = [.up, .down]
            popover.delegate = self
        }

        present(balloon, animated: true)
    }
}

extension BalloonMigrationViewController: UIPopoverPresentationControllerDelegate {
    // iPhone でもシートではなく吹き出しとして表示する
    func adaptivePresentationStyle(
        for _: UIPresentationController,
        traitCollection _: UITraitCollection
    ) -> UIModalPresentationStyle {
        .none
    }
}

/// マイグレーションガイドで紹介している、popover で表示する吹き出しの中身
final class PopoverBalloonViewController: UIViewController {
    private let text: String

    init(text: String) {
        self.text = text
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        let label = CharcoalTypography12()
        label.isBold = true
        label.text = text
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)

        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            label.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            label.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 12),
            label.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -12),
            label.widthAnchor.constraint(lessThanOrEqualToConstant: 240)
        ])
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        preferredContentSize = view.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
    }
}
