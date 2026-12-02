import Charcoal
import UIKit

final class SpinnerMigrationViewController: ComparisonViewController {
    private let inlineIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.startAnimating()
        return indicator
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        addHeader(SectionTitle.deprecated)
        addButton(title: "CharcoalSpinner.show()（2秒間表示）") {
            CharcoalSpinner.show()
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                CharcoalSpinner.dismiss()
            }
        }
        addButton(title: "transparentBackground: true（2秒間表示）") {
            CharcoalSpinner.show(transparentBackground: true)
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                CharcoalSpinner.dismiss()
            }
        }

        addHeader(SectionTitle.standard)
        addContent(inlineIndicator)
        addButton(title: "UIActivityIndicatorView（2秒間表示）") { [weak self] in
            self?.showOverlayIndicator(hasBackground: true)
        }
        addButton(title: "背景なし（2秒間表示）") { [weak self] in
            self?.showOverlayIndicator(hasBackground: false)
        }
        addNote("UIProgressView は進捗バーのため、回転するインジケーターには UIActivityIndicatorView を使います。")
    }

    /// `CharcoalSpinner.show()` 相当の表示。画面全体を覆うビューで背面のタップを止める
    private func showOverlayIndicator(hasBackground: Bool) {
        guard let window = view.window else { return }

        let overlay = UIView()
        overlay.backgroundColor = UIColor.white.withAlphaComponent(0.01)
        overlay.translatesAutoresizingMaskIntoConstraints = false

        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false

        let background = UIView()
        background.translatesAutoresizingMaskIntoConstraints = false
        if hasBackground {
            background.backgroundColor = CharcoalAsset.ColorPaletteGenerated.surface4.color
            background.layer.cornerRadius = 8
        }

        window.addSubview(overlay)
        overlay.addSubview(background)
        background.addSubview(indicator)

        NSLayoutConstraint.activate([
            overlay.leadingAnchor.constraint(equalTo: window.leadingAnchor),
            overlay.trailingAnchor.constraint(equalTo: window.trailingAnchor),
            overlay.topAnchor.constraint(equalTo: window.topAnchor),
            overlay.bottomAnchor.constraint(equalTo: window.bottomAnchor),

            background.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
            background.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),

            indicator.leadingAnchor.constraint(equalTo: background.leadingAnchor, constant: 24),
            indicator.trailingAnchor.constraint(equalTo: background.trailingAnchor, constant: -24),
            indicator.topAnchor.constraint(equalTo: background.topAnchor, constant: 24),
            indicator.bottomAnchor.constraint(equalTo: background.bottomAnchor, constant: -24)
        ])

        indicator.startAnimating()

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            indicator.stopAnimating()
            overlay.removeFromSuperview()
        }
    }
}
