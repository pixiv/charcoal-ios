# Charocal Balloons

Charcoal Balloons are designed to show a message in a balloon-shaped container.

@Metadata {
    @PageImage(
        purpose: card, 
        source: "Balloon", 
        alt: "Charcoal Balloons are designed to show a message in a balloon-shaped container.")
}


> Warning: このコンポーネントは deprecated です。今後のリリースで削除されます。
> 移行方法は <doc:MigrationGuideSwiftUI> / <doc:MigrationGuideUIKit> を参照してください。

## Usage

### SwiftUI

```swift
VStack {}
    .charcoalBalloon(isPresenting: $isPresenting, text: "Hello", dismissAfter: 2)
```

## Topics

### Creating SwiftUI Balloons

- ``SwiftUICore/View/charcoalBalloon(isPresenting:text:dismissAfter:action:)``

### Creating UIKit Balloons

- ``CharcoalBalloon/show(text:anchorView:interactionMode:spacingToScreen:gap:on:)``
