# Charocal Spinners

Charcoal Spinners are designed to display a loading state.

@Metadata {
    @PageImage(
        purpose: card, 
        source: "Spinners", 
        alt: "Charcoal spinners are designed to display a loading state.")
}

> Warning: このコンポーネントは deprecated です。今後のリリースで削除されます。
> 移行方法は <doc:MigrationGuideSwiftUI> / <doc:MigrationGuideUIKit> を参照してください。

## Usage

### SwiftUI Spinners

```swift
VStack {}
    .charcoalSpinner(isLoading: $isLoading)
```

### UIKit Spinners

```swift
CharcoalSpinner.show(spinnerSize: .medium, transparentBackground: true, interactionPassthrough: true, on: view)
```

## Topics

### Creating SwiftUI Spinners

- ``SwiftUICore/View/charcoalSpinner(isPresenting:spinnerSize:transparentBackground:interactionPassthrough:)``

### Creating UIKit Spinners

- ``CharcoalSpinner/show(spinnerSize:transparentBackground:interactionPassthrough:on:)``
- ``CharcoalSpinner/dismiss()``
