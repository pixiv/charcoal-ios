# Charocal Tooltips

Charcoal Tooltips can be used to provide additional information about an element when the user click on it.

@Metadata {
    @PageImage(
        purpose: card, 
        source: "Tooltips", 
        alt: "Charcoal Tooltips can be used to provide additional information about an element when the user click on it.")
}

> Warning: このコンポーネントは deprecated です。今後のリリースで削除されます。
> 移行方法は <doc:MigrationGuideSwiftUI> / <doc:MigrationGuideUIKit> を参照してください。

## Usage

### SwiftUI Tooltips

```swift
VStack {}
    .charcoalTooltip(isPresenting: $isPresenting, text: "This is a tooltip", dismissAfter: 2)
```

### UIKit Tooltips

```swift
CharcoalTooltip.show(text: "This is a tooltip", anchorView: view)
```

## Topics

### Creating SwiftUI Tooltips

- ``SwiftUICore/View``
- ``SwiftUICore/View/charcoalTooltip(isPresenting:text:dismissAfter:)``

### Creating UIKit Tooltips

- ``CharcoalTooltip``
- ``CharcoalTooltip/show(text:anchorView:on:)``
- ``CharcoalTooltip/dismiss(id:)``
