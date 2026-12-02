# UIKit マイグレーションガイド

廃止予定の Charcoal コンポーネントから、UIKit 標準 API への移行方法を紹介します。

## Overview

以下のコンポーネントは deprecated になり、今後のリリースで削除されます。

| 廃止されるコンポーネント | 移行先 |
| --- | --- |
| `CharcoalHintView` | 自前実装（サンプルあり） |
| `CharcoalBalloon` | `UIPopoverPresentationController` |
| `CharcoalTooltip` | TipKit（iOS 17 未満は `UIPopoverPresentationController`） |
| `CharcoalSpinner` | `UIActivityIndicatorView` |
| `CharcoalTextField` / `CharcoalTextFieldView` | `UITextField` |

Modal には UIKit 版がありません。SwiftUI 版の移行方法は <doc:MigrationGuideSwiftUI> を参照してください。

Typography や Button、Color など、廃止されないコンポーネントは引き続き使えます。
以下のサンプルでも、見た目を Charcoal に揃えるために使っています。

## Hints

`CharcoalHintView` はアイコン・テキスト・ボタンを並べただけのシンプルな UI です。
同じ見た目のビューは以下のように実装できます。必要に応じてプロジェクトにコピーして使ってください。

```swift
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
```

```swift
let hintView = HintView(text: "ブックマークしました", actionTitle: "編集") {
    print("編集 tapped")
}
```

## Balloon

`modalPresentationStyle = .popover` で吹き出しを表示します。
iPhone で吹き出しの形を保つには、`UIPopoverPresentationControllerDelegate` で `.none` を返します。
返さない場合、iPhone ではシートとして表示されます。

```swift
final class BalloonViewController: UIViewController {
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
```

```swift
final class ViewController: UIViewController, UIPopoverPresentationControllerDelegate {
    func showBalloon(anchorView: UIView) {
        let balloon = BalloonViewController(text: "Hello")
        balloon.modalPresentationStyle = .popover

        if let popover = balloon.popoverPresentationController {
            popover.sourceView = anchorView
            popover.sourceRect = anchorView.bounds
            popover.permittedArrowDirections = [.up, .down]
            popover.delegate = self
        }

        present(balloon, animated: true)
    }

    // iPhone でもシートではなく吹き出しとして表示する
    func adaptivePresentationStyle(
        for controller: UIPresentationController,
        traitCollection: UITraitCollection
    ) -> UIModalPresentationStyle {
        .none
    }
}
```

`CharcoalBalloon` の引数との対応は次のとおりです。

| `CharcoalBalloon.show` | 標準 API |
| --- | --- |
| `anchorView` | `popoverPresentationController.sourceView` / `sourceRect` |
| `interactionMode: .passThrough` | `popoverPresentationController.passthroughViews` に背面のビューを指定する |
| `CharcoalBalloon.dismiss(id:)` | `dismiss(animated:)` |

## Tooltip

### TipKit（iOS 17+）

機能の紹介やヒントの表示には TipKit を使います。
TipKit は表示回数や表示済みの状態を自動で管理し、一度閉じたヒントは再表示しません。

まず `Tip` を定義します。

```swift
import TipKit

struct FavoriteTip: Tip {
    var title: Text { Text("お気に入りに追加") }
    var message: Text? { Text("あとで見返したい作品を保存できます") }
}
```

アプリ起動時に一度だけ `Tips.configure()` を呼び出します。

```swift
func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
) -> Bool {
    if #available(iOS 17, *) {
        try? Tips.configure()
    }
    return true
}
```

`shouldDisplayUpdates` を監視し、表示すべきタイミングで `TipUIPopoverViewController` を表示します。

```swift
@available(iOS 17, *)
final class ViewController: UIViewController {
    private let favoriteButton = UIButton(type: .system)
    private let favoriteTip = FavoriteTip()
    private var tipObservationTask: Task<Void, Never>?

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        tipObservationTask = Task { @MainActor [weak self] in
            guard let self else { return }
            for await shouldDisplay in favoriteTip.shouldDisplayUpdates {
                if shouldDisplay {
                    let popover = TipUIPopoverViewController(favoriteTip, sourceItem: favoriteButton)
                    present(popover, animated: true)
                } else if presentedViewController is TipUIPopoverViewController {
                    dismiss(animated: true)
                }
            }
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        tipObservationTask?.cancel()
        tipObservationTask = nil
    }
}
```

ユーザーが該当の操作をしたら、`invalidate(reason:)` でヒントを閉じます。

```swift
favoriteTip.invalidate(reason: .actionPerformed)
```

吹き出しではなくインラインで表示したい場合は `TipUIView` を使います。

### TipKit が使えない場合

iOS 17 未満をサポートする場合や、タップするたびに表示したい場合（TipKit は閉じたヒントを再表示しません）は、
<doc:MigrationGuideUIKit#Balloon> と同じく `UIPopoverPresentationController` を使います。

```swift
func showTooltip(text: String, anchorView: UIView) {
    if #available(iOS 17, *) {
        // TipKit を使う
    } else {
        let tooltip = BalloonViewController(text: text)
        tooltip.modalPresentationStyle = .popover
        tooltip.popoverPresentationController?.sourceView = anchorView
        tooltip.popoverPresentationController?.sourceRect = anchorView.bounds
        tooltip.popoverPresentationController?.delegate = self
        present(tooltip, animated: true)
    }
}
```

## Spinner

`UIActivityIndicatorView` をそのまま使います。

> Note: `UIProgressView` は進捗を示すバー型のビューです。
> `CharcoalSpinner` のような回転するインジケーターには `UIActivityIndicatorView` を使ってください。

```swift
let indicator = UIActivityIndicatorView(style: .large)
indicator.hidesWhenStopped = true
indicator.translatesAutoresizingMaskIntoConstraints = false
view.addSubview(indicator)

NSLayoutConstraint.activate([
    indicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
    indicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
])

indicator.startAnimating()
// 読み込みが終わったら
indicator.stopAnimating()
```

| `CharcoalSpinner` | 標準 API |
| --- | --- |
| `CharcoalSpinner.show()` | `startAnimating()` |
| `CharcoalSpinner.dismiss()` | `stopAnimating()` |
| `spinnerSize` | `style`（`.medium` / `.large`）または `transform` |
| `transparentBackground: false` | インジケーターの背後に背景ビューを置く |
| `interactionPassthrough: false` | 画面全体を覆うビューを置いて、背面のタップを止める |
| `on: view` | インジケーターを追加する親ビュー |

## TextField

`UITextField` をそのまま使います。

```swift
let textField = UITextField()
textField.placeholder = "ニックネームを入力"
textField.borderStyle = .roundedRect
```

Charcoal の見た目に揃える場合は、背景色と角丸、内側の余白を指定します。

```swift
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

let textField = PaddedTextField()
textField.backgroundColor = CharcoalAsset.ColorPaletteGenerated.surface3.color
textField.textColor = CharcoalAsset.ColorPaletteGenerated.text2.color
textField.layer.cornerRadius = 4
```

`lengthLimit` 相当の文字数制限は、`UITextFieldDelegate` で実装します。

```swift
extension ViewController: UITextFieldDelegate {
    func textField(
        _ textField: UITextField,
        shouldChangeCharactersIn range: NSRange,
        replacementString string: String
    ) -> Bool {
        let current = textField.text ?? ""
        guard let range = Range(range, in: current) else { return false }
        let updated = current.replacingCharacters(in: range, with: string)
        return updated.count <= 10
    }
}
```

`CharcoalTextFieldView` のタイトル・文字数・エラーテキストは、`UIStackView` で `UILabel` と `UITextField` を並べて実装します。
エラー時の枠線は `layer.borderColor` / `layer.borderWidth` で表現できます。

```swift
textField.layer.borderWidth = hasError ? 1 : 0
textField.layer.borderColor = CharcoalAsset.ColorPaletteGenerated.assertive.color.cgColor
```
