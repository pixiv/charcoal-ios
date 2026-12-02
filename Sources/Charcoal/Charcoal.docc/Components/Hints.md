# Charocal Hints

Charcoal Hints are designed to display in page hints and tips to the user.

@Metadata {
    @PageImage(
        purpose: card, 
        source: "Hints", 
        alt: "Charcoal Hints are designed to display in page hints and tips to the user.")
}

> Warning: このコンポーネントは deprecated です。今後のリリースで削除されます。
> 移行方法は <doc:MigrationGuideSwiftUI> / <doc:MigrationGuideUIKit> を参照してください。

## Usage

### SwiftUI Hints

```swift
CharcoalHint(text: "ヒントテキストヒントテキスト", isPresenting: $isPresenting2)
```

### UIKit Hints

```swift
let hintView = CharcoalHintView(text: "ブックマークしました", action: CharcoalAction(title: "編集", actionCallback: {
    print("編集 taped")
}))
```

## Topics

### Creating SwiftUI Hints

- ``CharcoalHint``


### Creating UIKit Hints

- ``CharcoalHintView``
