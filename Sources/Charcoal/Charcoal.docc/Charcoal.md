# ``Charcoal``

PIXIV Design System

@Metadata {
    @PageImage(
        purpose: icon, 
        source: "charcoal-icon", 
        alt: "A technology icon representing the Charcoal framework.")
}

### Featured

@Links(visualStyle: detailedGrid) {
    - <doc:Typographies>
    - <doc:Buttons>
    - <doc:Tooltips>
    - <doc:Spinners>
    - <doc:Toasts>
    - <doc:Balloons>
    - <doc:Textfields>
    - <doc:Modals>
    - <doc:Hints>
    - <doc:Switch>
}

### Migration Guides

Modal・Hints・Balloons・Tooltips・Spinners・TextFields は deprecated になり、今後のリリースで削除されます。
以下のガイドを参考に、標準 API へ移行してください。

- <doc:MigrationGuideSwiftUI>
- <doc:MigrationGuideUIKit>

### Installation

Swift Package Managerを使ってライブラリをインストールすることができます。

```swift
dependencies: [
  .package(url: "https://github.com/pixiv/charcoal-ios", .upToNextMajor(from: "1.0.0"))
]
```
