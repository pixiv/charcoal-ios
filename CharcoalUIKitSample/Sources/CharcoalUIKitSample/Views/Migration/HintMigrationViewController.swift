import Charcoal
import UIKit

final class HintMigrationViewController: ComparisonViewController {
    override func viewDidLoad() {
        super.viewDidLoad()

        addHeader(SectionTitle.deprecated)
        addContent(CharcoalHintView(text: "ブックマークしました"))
        addContent(CharcoalHintView(text: "ブックマークしました", action: CharcoalAction(title: "編集") {
            print("編集 tapped")
        }))

        addHeader(SectionTitle.standard)
        addContent(HintView(text: "ブックマークしました"))
        addContent(HintView(text: "ブックマークしました", actionTitle: "編集") {
            print("編集 tapped")
        })
    }
}

/// マイグレーションガイドで紹介している `CharcoalHintView` の代替実装
final class HintView: UIView {
    private let stackView = UIStackView()
    private let iconView = UIImageView(image: CharcoalAsset.Images.info16.image)
    private let label = CharcoalTypography14()
    private let actionButton = CharcoalPrimarySButton()

    init(text: String, actionTitle: String? = nil, action: (() -> Void)? = nil) {
        super.init(frame: .zero)

        backgroundColor = CharcoalAsset.ColorPaletteGenerated.surface3.color
        layer.cornerRadius = 8
        layer.cornerCurve = .continuous

        label.text = text
        label.numberOfLines = 0
        label.textColor = CharcoalAsset.ColorPaletteGenerated.text1.color

        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = 4
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.addArrangedSubview(iconView)
        stackView.addArrangedSubview(label)

        if let actionTitle, let action {
            actionButton.setTitle(actionTitle, for: .normal)
            actionButton.addAction(UIAction { _ in action() }, for: .touchUpInside)
            actionButton.setContentHuggingPriority(.required, for: .horizontal)
            stackView.addArrangedSubview(actionButton)
        }

        addSubview(stackView)
        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 16),
            iconView.heightAnchor.constraint(equalToConstant: 16),
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
