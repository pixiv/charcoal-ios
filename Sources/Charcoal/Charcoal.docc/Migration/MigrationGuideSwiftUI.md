# SwiftUI マイグレーションガイド

廃止予定の Charcoal コンポーネントから、SwiftUI 標準 API への移行方法を紹介します。

## Overview

以下のコンポーネントは deprecated になり、今後のリリースで削除されます。

| 廃止されるコンポーネント | 移行先 |
| --- | --- |
| `charcoalModal(...)` | `sheet` / `fullScreenCover` |
| `CharcoalHint` | 自前実装（サンプルあり） |
| `charcoalBalloon(...)` | `popover` |
| `charcoalTooltip(...)` | TipKit（iOS 17 未満は `popover`） |
| `charcoalSpinner(...)` / `CharcoalSpinner` | `ProgressView` |
| `charcoalTextField(...)` | `TextField` |

Typography や Button、Color など、廃止されないコンポーネントは引き続き使えます。
以下のサンプルでも、見た目を Charcoal に揃えるために使っています。

## Modal

### ボトムシート（`style: .bottomSheet`）

`sheet` と `presentationDetents`（iOS 16+）を使います。

```swift
struct ContentView: View {
    @State private var isPresented = false

    var body: some View {
        Button("Open") { isPresented = true }
            .charcoalPrimaryButton(size: .medium)
            .sheet(isPresented: $isPresented) {
                VStack(spacing: 16) {
                    Text("Title")
                        .charcoalTypography20Bold()
                    Text("Hello This is a bottom sheet")
                        .charcoalTypography14Regular()

                    Button {
                        isPresented = false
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
```

`charcoalModal` の引数との対応は次のとおりです。

| `charcoalModal` | 標準 API |
| --- | --- |
| `title` | シートの中に `Text` を置く |
| `tapBackgroundToDismiss: false` | `.interactiveDismissDisabled()` |
| `maxWidth` | コンテンツに `.frame(maxWidth:)` を指定する |
| `actions` | シートの中にボタンを並べる |
| `duration` | 指定不可（システムのアニメーション） |

### センターダイアログ（`style: .center`）

ボタンを並べるだけの確認ダイアログであれば、`alert` が最もシンプルです。

```swift
.alert("Title", isPresented: $isPresented) {
    Button("OK") {}
    Button("Dismiss", role: .cancel) {}
} message: {
    Text("Hello This is a center dialog")
}
```

自由なレイアウトが必要な場合は、`fullScreenCover` を背景透過にして中央にコンテンツを置きます。
`presentationBackground` は iOS 16.4 以降で使えます。

```swift
.fullScreenCover(isPresented: $isPresented) {
    VStack(spacing: 16) {
        Text("Title").charcoalTypography20Bold()
        Text("Hello This is a center dialog").charcoalTypography14Regular()
        Button {
            isPresented = false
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
    .presentationBackground(Color.black.opacity(0.6))
}
```

> Note: `fullScreenCover` は下からスライドして表示されます。
> フェードで表示したい場合は、アニメーションを無効にして表示し、中のコンテンツ側でアニメーションさせてください。
>
> ```swift
> var transaction = Transaction()
> transaction.disablesAnimations = true
> withTransaction(transaction) {
>     isPresented = true
> }
> ```

## Hints

`CharcoalHint` はアイコン・テキスト・ボタンを並べただけのシンプルな UI です。
同じ見た目のビューは以下のように実装できます。必要に応じてプロジェクトにコピーして使ってください。

```swift
struct HintView: View {
    let text: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        HStack(spacing: 4) {
            Image(charcoalIcon: .info16)
            Text(text)
                .charcoalTypography14Regular()
                .charcoalOnSurfaceText1()
                .frame(maxWidth: .infinity, alignment: .leading)

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .charcoalPrimaryButton(size: .small)
            }
        }
        .padding(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
        .background(charcoalColor: .surface3)
        .cornerRadius(8)
    }
}
```

`isPresenting` で表示を切り替えていた場合は、呼び出し側で `if` を使います。

```swift
if isHintPresented {
    HintView(text: "ヒントテキスト", actionTitle: "閉じる") {
        isHintPresented = false
    }
}
```

## Balloon

`popover` で吹き出しを表示します。
iPhone で吹き出しの形を保つには、`presentationCompactAdaptation(.popover)`（iOS 16.4+）を指定します。
指定しないと、iPhone ではシートとして表示されます。

```swift
struct ContentView: View {
    @State private var isPresented = false

    var body: some View {
        Button("Show balloon") { isPresented = true }
            .popover(isPresented: $isPresented, arrowEdge: .bottom) {
                HStack(spacing: 8) {
                    Text("Hello")
                        .charcoalTypography12Bold()
                    Button {
                        isPresented = false
                    } label: {
                        Image(systemName: "xmark")
                    }
                }
                .padding(12)
                .presentationCompactAdaptation(.popover)
            }
    }
}
```

`dismissAfter` 相当の挙動は `task` で実装できます。

```swift
.popover(isPresented: $isPresented) {
    Text("Hello")
        .padding(12)
        .presentationCompactAdaptation(.popover)
        .task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            isPresented = false
        }
}
```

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
@main
struct MyApp: App {
    init() {
        try? Tips.configure()
    }

    var body: some Scene {
        WindowGroup { ContentView() }
    }
}
```

表示したいビューに `popoverTip` を付けます。

```swift
struct ContentView: View {
    private let favoriteTip = FavoriteTip()

    var body: some View {
        Button {
            favoriteTip.invalidate(reason: .actionPerformed)
        } label: {
            Image(systemName: "heart")
        }
        .popoverTip(favoriteTip)
    }
}
```

吹き出しではなくインラインで表示したい場合は `TipView(favoriteTip)` を使います。

### TipKit が使えない場合

iOS 17 未満をサポートする場合や、タップするたびに表示したい場合（TipKit は閉じたヒントを再表示しません）は、
<doc:MigrationGuideSwiftUI#Balloon> と同じく `popover` を使います。

```swift
struct InfoButton: View {
    @State private var isPresented = false

    var body: some View {
        Button {
            isPresented = true
        } label: {
            Image(systemName: "info.circle")
        }
        .popover(isPresented: $isPresented) {
            Text("This is a tooltip")
                .charcoalTypography12Regular()
                .padding(8)
                .presentationCompactAdaptation(.popover)
        }
    }
}
```

iOS 17 以上かどうかで切り替える場合は次のようにします。

```swift
if #available(iOS 17, *) {
    button.popoverTip(favoriteTip)
} else {
    button.popover(isPresented: $isPresented) {
        Text("This is a tooltip")
            .padding(8)
            .presentationCompactAdaptation(.popover)
    }
}
```

> Note: `presentationCompactAdaptation` は iOS 16.4 以降で使えます。
> iOS 16.4 未満の iPhone では popover がシートとして表示されるため、
> 吹き出しの形が必要な場合は `overlay` で自前で表示してください。

## Spinner

`ProgressView` をそのまま使います。

```swift
ProgressView()
    .controlSize(.large)
```

`charcoalSpinner(isPresenting:)` のように画面全体に重ねて表示する場合は、`overlay` を使います。

```swift
content
    .overlay {
        if isLoading {
            ProgressView()
                .controlSize(.large)
                .padding(24)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                // interactionPassthrough: false 相当（背面のタップを無効化）
                .background(Color.white.opacity(0.01))
        }
    }
```

| `charcoalSpinner` | 標準 API |
| --- | --- |
| `spinnerSize` | `.controlSize(_:)` または `.scaleEffect(_:)` |
| `transparentBackground: true` | `.background` を指定しない |
| `interactionPassthrough: true` | 全面の背景（`Color.white.opacity(0.01)`）を置かない |

## TextField

`TextField` をそのまま使います。
ラベル・文字数・補足テキストは、`VStack` で `TextField` の上下に並べます。

```swift
struct ProfileNameField: View {
    @State private var name = ""
    private let limit = 10

    private var hasError: Bool { name.count > limit }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ニックネーム")
                .charcoalTypography14Regular()
                .charcoalOnSurfaceText1()

            HStack(spacing: 10) {
                TextField("ニックネームを入力", text: $name)
                    .charcoalTypography14Regular(isSingleLine: true)
                Text("\(name.count)/\(limit)")
                    .charcoalTypography14Regular(isSingleLine: true)
                    .foregroundStyle(charcoalColor: hasError ? .assertive : .text3)
            }
            .padding(EdgeInsets(top: 10, leading: 8, bottom: 10, trailing: 8))
            .background(charcoalColor: .surface3)
            .cornerRadius(4)

            if hasError {
                Text("\(limit)文字以内で入力してください")
                    .charcoalTypography14Regular()
                    .foregroundStyle(charcoalColor: .assertive)
            }
        }
    }
}
```

| `charcoalTextField` | 標準 API |
| --- | --- |
| `label` | `TextField` の上に `Text` を置く |
| `countLabel` | `TextField` の横に `Text` を置く |
| `assistiveText` | `TextField` の下に `Text` を置く |
| `hasError` | 呼び出し側の状態に応じて色を変える |
