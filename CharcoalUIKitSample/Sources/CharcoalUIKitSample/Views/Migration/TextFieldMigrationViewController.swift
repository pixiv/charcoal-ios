import Charcoal
import UIKit

final class TextFieldMigrationViewController: ComparisonViewController {
    private let lengthLimit = 10

    // Charcoal
    private let charcoalTextFieldView = CharcoalTextFieldView()

    // Standard API
    private let titleLabel = CharcoalTypography14()
    private let standardTextField = PaddedTextField()
    private let countLabel = CharcoalTypography14()
    private let errorLabel = CharcoalTypography14()
    private let roundedRectTextField = UITextField()

    override func viewDidLoad() {
        super.viewDidLoad()

        addHeader(SectionTitle.deprecated)
        charcoalTextFieldView.title = "ニックネーム"
        charcoalTextFieldView.placeholder = "ニックネームを入力"
        charcoalTextFieldView.lengthLimit = lengthLimit
        charcoalTextFieldView.assertiveText = "\(lengthLimit)文字以内で入力してください"
        charcoalTextFieldView.updateCountLabel(text: "0/\(lengthLimit)", hasError: false)
        charcoalTextFieldView.charcoalTextField.addAction(UIAction { [weak self] _ in
            self?.updateCharcoalTextField()
        }, for: .editingChanged)
        addContent(charcoalTextFieldView)

        addHeader(SectionTitle.standard)
        addContent(makeStandardTextField())

        addHeader("\(SectionTitle.standard) - roundedRect")
        roundedRectTextField.placeholder = "ニックネームを入力"
        roundedRectTextField.borderStyle = .roundedRect
        roundedRectTextField.delegate = self
        addContent(roundedRectTextField)
        addNote("UITextFieldDelegate で \(lengthLimit) 文字を超える入力を制限しています。")
    }

    private func updateCharcoalTextField() {
        let count = charcoalTextFieldView.charcoalTextField.text?.count ?? 0
        let hasError = count > lengthLimit
        charcoalTextFieldView.updateCountLabel(text: "\(count)/\(lengthLimit)", hasError: hasError)
        charcoalTextFieldView.setHasError(hasError)
        if hasError {
            charcoalTextFieldView.showAssertiveText(text: charcoalTextFieldView.assertiveText ?? "")
        } else {
            charcoalTextFieldView.hideAssertiveText()
        }
    }

    /// `CharcoalTextFieldView` 相当のタイトル・文字数・エラーテキストを `UIStackView` で組み立てる
    private func makeStandardTextField() -> UIView {
        titleLabel.text = "ニックネーム"
        titleLabel.textColor = CharcoalAsset.ColorPaletteGenerated.text1.color

        standardTextField.placeholder = "ニックネームを入力"
        standardTextField.backgroundColor = CharcoalAsset.ColorPaletteGenerated.surface3.color
        standardTextField.textColor = CharcoalAsset.ColorPaletteGenerated.text2.color
        standardTextField.layer.cornerRadius = 4
        standardTextField.layer.borderColor = CharcoalAsset.ColorPaletteGenerated.assertive.color.cgColor
        standardTextField.addAction(UIAction { [weak self] _ in
            self?.updateStandardTextField()
        }, for: .editingChanged)

        countLabel.setContentHuggingPriority(.required, for: .horizontal)
        countLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        errorLabel.text = "\(lengthLimit)文字以内で入力してください"
        errorLabel.numberOfLines = 0
        errorLabel.textColor = CharcoalAsset.ColorPaletteGenerated.assertive.color

        let fieldRow = UIStackView(arrangedSubviews: [standardTextField, countLabel])
        fieldRow.axis = .horizontal
        fieldRow.spacing = 10

        let stackView = UIStackView(arrangedSubviews: [titleLabel, fieldRow, errorLabel])
        stackView.axis = .vertical
        stackView.spacing = 8

        updateStandardTextField()
        return stackView
    }

    private func updateStandardTextField() {
        let count = standardTextField.text?.count ?? 0
        let hasError = count > lengthLimit
        countLabel.text = "\(count)/\(lengthLimit)"
        countLabel.textColor = hasError
            ? CharcoalAsset.ColorPaletteGenerated.assertive.color
            : CharcoalAsset.ColorPaletteGenerated.text3.color
        standardTextField.layer.borderWidth = hasError ? 1 : 0
        errorLabel.isHidden = !hasError
    }
}

extension TextFieldMigrationViewController: UITextFieldDelegate {
    // lengthLimit 相当の文字数制限
    func textField(
        _ textField: UITextField,
        shouldChangeCharactersIn range: NSRange,
        replacementString string: String
    ) -> Bool {
        let current = textField.text ?? ""
        guard let range = Range(range, in: current) else { return false }
        let updated = current.replacingCharacters(in: range, with: string)
        return updated.count <= lengthLimit
    }
}

/// マイグレーションガイドで紹介している、内側に余白を持たせた `UITextField`
final class PaddedTextField: UITextField {
    private let padding = UIEdgeInsets(top: 10, left: 8, bottom: 10, right: 8)

    override func textRect(forBounds bounds: CGRect) -> CGRect {
        bounds.inset(by: padding)
    }

    override func editingRect(forBounds bounds: CGRect) -> CGRect {
        bounds.inset(by: padding)
    }

    override func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        bounds.inset(by: padding)
    }
}
