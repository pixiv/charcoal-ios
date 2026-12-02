import Charcoal
import UIKit

/// 廃止予定の Charcoal コンポーネントと、移行先の標準 API を並べて比較する画面の基底クラス
class ComparisonViewController: UIViewController {
    enum SectionTitle {
        static let deprecated = "Charcoal (Deprecated)"
        static let standard = "Standard API"
    }

    private let scrollView: UIScrollView = {
        let view = UIScrollView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.keyboardDismissMode = .interactive
        return view
    }()

    private let stackView: UIStackView = {
        let view = UIStackView()
        view.axis = .vertical
        view.spacing = 16
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = CharcoalAsset.ColorPaletteGenerated.background1.color

        view.addSubview(scrollView)
        scrollView.addSubview(stackView)

        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stackView.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -16),
            stackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 16),
            stackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -16)
        ])
    }

    /// セクションの見出しを追加する
    func addHeader(_ text: String) {
        let label = CharcoalTypography14()
        label.isBold = true
        label.text = text
        label.textColor = CharcoalAsset.ColorPaletteGenerated.text2.color
        if stackView.arrangedSubviews.last != nil {
            stackView.setCustomSpacing(32, after: stackView.arrangedSubviews.last!)
        }
        stackView.addArrangedSubview(label)
    }

    /// 補足説明を追加する
    func addNote(_ text: String) {
        let label = CharcoalTypography12()
        label.text = text
        label.numberOfLines = 0
        label.textColor = CharcoalAsset.ColorPaletteGenerated.text3.color
        stackView.addArrangedSubview(label)
    }

    /// 任意のビューを追加する
    func addContent(_ content: UIView) {
        stackView.addArrangedSubview(content)
    }

    /// タイトルとボタンを横に並べた行を追加し、ボタンを返す（吹き出しのアンカーに使う）
    @discardableResult
    func addRow(title: String, buttonImage: UIImage?, handler: @escaping (UIButton) -> Void) -> UIButton {
        let label = CharcoalTypography14()
        label.text = title
        label.numberOfLines = 0

        let button = UIButton(type: .system)
        button.setImage(buttonImage, for: .normal)
        button.addAction(UIAction { action in
            if let sender = action.sender as? UIButton {
                handler(sender)
            }
        }, for: .touchUpInside)
        button.setContentHuggingPriority(.required, for: .horizontal)

        let row = UIStackView(arrangedSubviews: [label, button])
        row.axis = .horizontal
        row.spacing = 8
        stackView.addArrangedSubview(row)

        return button
    }

    /// テキストボタンを追加する
    func addButton(title: String, handler: @escaping () -> Void) {
        let button = CharcoalDefaultMButton()
        button.setTitle(title, for: .normal)
        button.addAction(UIAction { _ in handler() }, for: .touchUpInside)
        stackView.addArrangedSubview(button)
    }
}
