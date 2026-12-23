# RetailUI

[![Build](https://github.com/BenjiLoyaApple/RetailUI/actions/workflows/build.yml/badge.svg)](https://github.com/BenjiLoyaApple/RetailUI/actions/workflows/build.yml)

SwiftUI components for store apps on iOS 26 and macOS 26: a checkout button that turns into a spinner, option chips, field tiles, a receipt, a bento grid, order progress, ratings and motion effects. The components take plain values — strings, numbers, colors and closures — and know nothing about your models.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="Assets/overview-dark.png">
  <img src="Assets/overview.png" alt="RetailUI overview">
</picture>

RetailUI builds on [DesignKit](https://github.com/BenjiLoyaApple/DesignKit), which has the general parts: capsule buttons, cards, badges, skeletons and toasts.

## Requirements

- iOS 26 / macOS 26
- Swift 6.2, Xcode 26

## Installation

**Xcode:** File → Add Package Dependencies… → paste the URL below → add the `RetailUI` library to your app targets.

```
https://github.com/BenjiLoyaApple/RetailUI
```

**Package.swift:**

```swift
dependencies: [
    .package(url: "https://github.com/BenjiLoyaApple/RetailUI", from: "0.1.0")
],
targets: [
    .target(name: "MyApp", dependencies: ["RetailUI"])
]
```

Then import it where you use the components:

```swift
import RetailUI
```

## Rules

- **Plain values in, closures out.** A component never takes a model or a view model. Map your data at the call site.
- **Cards don't contain their own tap.** Wrap a card in a `Button`; `.buttonStyle(.pressable)` from DesignKit makes it shrink under the finger.
- **Texts are shown as they are.** Pass `String(localized:)`. Only `SectionStack` takes a localized literal.
- **Color is a parameter.** The accent is orange by default; pass `tint:` to change it. Neutral colors follow light and dark mode.
- **Reduce Motion:** `BentoGrid`, `ReceiptCard`, `GlowBackground`, `FieldTile` and `TiltReader` follow it on their own. For `.fog` and its variants pass `scales: !reduceMotion`, and don't trigger `ParticleBurst` while it is on.

## Buttons

<img src="Assets/buttons.png" width="402" alt="Buttons">

`LoadingBottomButton` shrinks into a circle with a spinner while work runs, then shows a check mark. You own the phase:

```swift
@State private var phase = LoadingBottomButton.Phase.idle

LoadingBottomButton(title: "Place Order · $120", phase: phase, tint: .orange, foreground: .white) {
    Task {
        phase = .loading
        phase = await placeOrder() ? .success : .idle
    }
}
```

`BottomButton` is the plain version, as wide as the screen. The title of both rolls when it changes, so a price in it animates.

## Chips, stepper and icons

<img src="Assets/chips.png" width="402" alt="Chips, stepper and icons">

```swift
Button { color = .blue } label: {
    ChoiceChip(title: "Blue", swatch: .blue, isSelected: color == .blue)
}
.buttonStyle(.plain)

QuantityStepper(value: stock, isChanged: stock != savedStock) { stock = $0 }

ContactIcon(systemName: "phone.fill", isProminent: true)

TileIcon(systemName: "calendar")
```

## Fields

<img src="Assets/fields.png" width="402" alt="Fields">

`FieldTile` wraps any input with a title, a clear button and an error. It gets an outline while focused and shakes when `failedAttempts` grows and it still has an error.

```swift
FieldTile(title: "Full name", error: nameError, isFocused: focus == .name, failedAttempts: attempts, onClear: { name = "" }) {
    TextField("John Doe", text: $name)
        .focused($focus, equals: .name)
}

SwitchTile(title: "Visible in Catalog", detail: "Customers can see and buy it", isOn: $isVisible)
```

| Parameter | Default |
| --- | --- |
| `style` | `.glass`, or `.plain` for a gray fill |
| `cornerRadius` | 26 |

## Surfaces

<img src="Assets/surfaces.png" width="402" alt="Surfaces">

```swift
TiltReader { tilt in
    MemberCard()
        .background { SheenSurface(tilt: tilt) }        // light moves with scrolling and tilt
}

Text("Audio")
    .frame(maxWidth: .infinity, minHeight: 130)
    .photoTile(alignment: .bottomTrailing) {            // gray tile with artwork behind the content
        Image(.headphones)
    }

Text("Glass")
    .padding()
    .glassTile()                                        // Liquid Glass, best over GlowBackground
```

`GlowBackground(progress:)` fills the screen with two soft lights that drift as `progress` goes from 0 to 1.

## Receipt

<img src="Assets/receipt.png" width="402" alt="Receipt">

`ReceiptCard` slides out from the top like paper from a printer.

```swift
ReceiptCard {
    LabeledContent("iPhone 18 Pro", value: "$1,099")
    ReceiptDivider()
    LabeledContent("Total", value: "$1,099")
}
```

## Bento grid

<img src="Assets/bento.png" width="402" alt="Bento grid">

`BentoGrid` mixes wide, tall and compact cards and fills the page without gaps for any number of items. It tells each card the size it got.

```swift
BentoGrid(items: categories) { category, size in
    CategoryCard(title: category.title, size: size)
}
```

## Tabs and wrapping chips

<img src="Assets/tabs.png" width="402" alt="Tabs and wrapping chips">

```swift
TitleTabStrip(
    tabs: [TitleTab(id: "all", title: "All"), TitleTab(id: "flagship", title: "Flagship")],
    selectedID: tab
) { tab = $0 }

FlowLayout {
    ForEach(tags, id: \.self) { ChoiceChip(title: $0) }
}
```

## Sections

<img src="Assets/sections.png" width="402" alt="Sections">

```swift
SectionStack(title: "New Arrivals", action: { openNewArrivals() }) {
    ProductRow(products)
}

SectionHeader(title: "Variants") {
    Button("Edit all") { editVariants() }
}
```

## Motion and text

<img src="Assets/motion.png" width="402" alt="Motion and text">

```swift
Text("Your order is on its way")
    .textRenderer(RevealTextRenderer(progress: isShown ? 1 : 0))    // letter by letter

TileView(tile)
    .fogEntrance(index: index, isShown: isShown)                    // tiles appear one after another

photo
    .transition(FogTransition())

Text("\(Text("Alex Morgan").phraseAccent()) is waiting for you to confirm the order.")
    .phraseStyle()

ParticleBurst(trigger: ordersPlaced)                                // confetti
```

## Progress and shares

<img src="Assets/steps.png" width="402" alt="Progress and shares">

```swift
StepProgressBar(step: 2)
StepLabels(titles: ["Placed", "Confirmed", "In Delivery", "Completed"], current: 2)

ShareRow(title: "iPhone 18 Pro", detail: "12 pcs", value: "$13,188", share: 0.75)
```

## Numbers and people

<img src="Assets/stats.png" width="402" alt="Numbers and people">

```swift
StatTile(title: "Orders", value: "12")

PersonCard(name: "Alex Morgan", detail: "New York · 5 orders", value: "$1,240", badge: "VIP") {
    AvatarView(url: user.photoURL)
}
```

## Ratings

<img src="Assets/ratings.png" width="402" alt="Ratings">

```swift
RatingDistribution(average: 4.7, starCounts: [0, 0, 0, 1, 2], caption: "3 reviews")

StarRating(rating: 4)
StarPicker(rating: $rating)
```

## Platforms

Everything builds for iOS and macOS. `TiltReader` reads the motion sensors on iPhone and iPad only; on a Mac the tilt stays at zero.

## Previews

Every component file has an Xcode Preview. Open `Package.swift` in Xcode and use the canvas to try the components without an app.

## License

RetailUI is available under the MIT license. See [LICENSE](LICENSE).
