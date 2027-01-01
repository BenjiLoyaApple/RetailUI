# RetailUI

[![Build](https://github.com/BenjiLoyaApple/RetailUI/actions/workflows/build.yml/badge.svg)](https://github.com/BenjiLoyaApple/RetailUI/actions/workflows/build.yml)
![Swift 6.2](https://img.shields.io/badge/Swift-6.2-F05138?logo=swift&logoColor=white)
![iOS 26 · macOS 26](https://img.shields.io/badge/iOS_26_·_macOS_26-lightgrey?logo=apple)
[![MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

SwiftUI components for a store app, from the catalog to the packed order. More than ninety parts that look like one design: product and category cards, photos cut out of their white background, a receipt, a checkout button that turns into a spinner, orders on a map, a loyalty card that catches the light, and the tiles of an admin panel.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/overview-dark.png">
    <img src="Assets/overview.png" width="900" alt="RetailUI overview">
  </picture>
</p>

- **Plain values only.** Strings, numbers, colors and closures. No models, no view models, no networking of its own.
- **Light and dark.** Every component is drawn for both.
- **Motion included.** Text appears letter by letter, digits roll, photos come out of fog. Everything follows Reduce Motion or lets you turn it off.
- **Tested in a real app.** The components come from a store app and its admin panel.

## Contents

| | |
| --- | --- |
| [Installation](#installation) | [Setup](#setup) · [Rules](#rules) |
| [Catalog and products](#catalog-and-products) | `BentoGrid` `CategoryCard` `ProductCard` `ProductGrid` `PriceLabel` |
| [Product photos](#product-photos) | `CutoutImage` `ProductCutout` |
| [Buttons](#buttons) | `LoadingBottomButton` `BottomButton` `.capsule` `.circle` `ActionPill` `FavoriteButton` `ContactIcon` `TileIcon` |
| [Chips and controls](#chips-and-controls) | `ChoiceChip` `FlowLayout` `QuantityStepper` `SwitchTile` |
| [Forms](#forms) | `FieldTile` `InputTile` `MoneyTile` `DateTile` `PhotoPickTile` |
| [Checkout](#checkout) | `ReceiptCard` `ReceiptItemRow` `AddressTile` `AddTile` `PackingBag` |
| [Orders](#orders) | `ActiveOrderCard` `OrderCard` `OrderSteps` `OrderItemCircles` `StepProgressBar` |
| [Loyalty](#loyalty) | `LoyaltyCard` `VipBanner` |
| [Navigation and sections](#navigation-and-sections) | `FloatingTabBar` `GlassSearchBar` `TitleTabStrip` `SectionStack` `SectionHeader` `RetryView` |
| [Admin panel](#admin-panel) | `RevenueTile` `SalesChartTile` `AdminTile` `AdminOrderCard` `PersonCard` `StatTile` `ShareRow` `StockBadge` |
| [Mac admin panel](#mac-admin-panel) | `MetricTile` `SalesLineCard` `ShareDonutCard` `OrderMiniRow` `ProductCatalogCard` `PromotionCard` `OrderCalendarCard` `AdminTableColumns` `EditorLayout` |
| [Reviews and details](#reviews-and-details) | `RatingDistribution` `StarRating` `StarPicker` `StackedInfoRow` `NoteTile` |
| [Cards, badges and pickers](#cards-badges-and-pickers) | `Card` `.card()` `Badge` `ChipPicker` `.pressable` |
| [Messages and loading](#messages-and-loading) | `Toast` `.skeleton()` |
| [Surfaces](#surfaces) | `.photoTile()` `.glassTile()` `SheenSurface` `GlowBackground` `MapTileBackground` |
| [Motion and text](#motion-and-text) | `SymbolText` `AnimatedNumberText` `GoldText` `RevealTextRenderer` `.fog()` `.phraseStyle()` `ParticleBurst` `TiltReader` |

RetailUI has no dependencies.

## Installation

Needs iOS 26 or macOS 26, Swift 6.2 and Xcode 26.

**Xcode:** File → Add Package Dependencies… → paste the URL → add the `RetailUI` library to your app target.

```
https://github.com/BenjiLoyaApple/RetailUI
```

**Package.swift:**

```swift
dependencies: [
    .package(url: "https://github.com/BenjiLoyaApple/RetailUI", from: "0.7.0")
],
targets: [
    .target(name: "MyApp", dependencies: ["RetailUI"])
]
```

## Setup

Nothing is required. If your app has its own image cache, let the cut out photos go through it, once at launch:

```swift
import RetailUI

ProductCutout.loader = { url in await MyImageLoader.image(for: url)?.cgImage }
```

Then a product page is a few lines:

```swift
ScrollView {
    ProductGrid(items: products, onLastAppear: { await model.loadNextPage() }) { product in
        Button { open(product) } label: {
            ProductCard(
                title: product.title,
                brand: product.brand,
                price: product.price.formatted(.currency(code: "USD")),
                isFavorite: model.isFavorite(product),
                onToggleFavorite: { model.toggleFavorite(product) }
            ) {
                AsyncImage(url: product.photoURL) { $0.resizable().scaledToFill() } placeholder: { Color.clear }
            }
        }
        .buttonStyle(.pressable)        // shrinks under the finger
    }
}
```

### Currency signs

A new currency sign, such as the dirham's `U+20C3`, is missing from the system font and shows as an empty box. Give the components a custom symbol for it once, at the root:

```swift
ContentView()
    .environment(\.textSymbols, ["\u{20C3}": Image("dirham", label: Text("AED"))])
```

Every price in a component then draws the symbol in the size, weight and color of its text. In your own views use `SymbolText(price)` instead of `Text(price)`. System alerts, menus and notifications can't show the image: write the currency code there.

## Rules

- **Map your data at the call site.** A component never takes a model. This keeps it easy to preview and to use twice.
- **Cards don't contain their own tap.** Wrap a card in a `Button`; `.buttonStyle(.pressable)` makes it shrink under the finger.
- **Texts are shown as they are.** Pass `String(localized:)`. Only `SectionStack`, `Card`, `Badge` and `DetailRow` take a localized literal.
- **Money is text or minor units.** A still price is a `String`. Where digits roll, pass an `Int` and a `format` closure.
- **The accent is a parameter.** It is orange by default; pass `tint:` to change it.
- **Reduce Motion** is followed by the components on their own. For `.fog` and its variants pass `scales: !reduceMotion`, and don't trigger `ParticleBurst` while it is on.

## Catalog and products

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/catalog-dark.png">
    <img src="Assets/catalog.png" width="402" alt="Catalog as a bento grid">
  </picture>
</p>

`BentoGrid` mixes wide, tall and compact cards and fills the page without gaps for any number of items. It tells each card the size it got, and `CategoryCard` places the product for that size. The photo drifts a little while the page scrolls.

```swift
BentoGrid(items: categories) { category, size in
    CategoryCard(title: category.title, artwork: .url(category.photoURL), size: size)
}
```

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/products-dark.png">
    <img src="Assets/products.png" width="402" alt="Product cards and prices">
  </picture>
</p>

`ProductCard` takes the photo as a view, so it works with any image loader. The title always takes two lines and cards in a row line up.

```swift
ProductCard(
    title: "Orbit X1 Pro",
    brand: "Orbit",
    price: "$999",
    oldPrice: "$1,099",
    badge: .accent("SALE"),             // or .quiet("Out of stock")
    isFavorite: isFavorite,
    onToggleFavorite: toggleFavorite
) {
    ProductPhoto(url)
}

PriceLabel("$999", oldPrice: "$1,099")

PriceLabel(amount: variant.priceMinor, font: .title3) { $0.money() }    // the digits roll when the variant changes
```

## Product photos

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/photos-dark.png">
    <img src="Assets/photos.png" width="402" alt="Product photos without their background">
  </picture>
</p>

Store photos usually come on white, which looks like a box on a gray or a dark tile. `CutoutImage` removes the background, crops to the product and fits it into the frame. The result is cached, and equal photos on the screen are loaded once.

```swift
CutoutImage(artwork: .url(photoURL), alignment: .bottom, glows: true)
    .frame(height: 170)
    .photoTile()

CutoutImage(artwork: .symbol("tshirt"))                                 // no photo yet
```

| Setting | What it does |
| --- | --- |
| `ProductCutout.loader` | Loads a photo by its URL. The default one uses `URLSession`. |
| `ProductCutout.method` | `.color` removes the light color connected to the edges: fast and exact for studio photos. `.vision` asks the Vision framework for the subject. |
| `ProductCutout.prefetch(_:)` | Prepares photos before their screen opens. |
| `ProductCutout.makeTransparent(from:)` | Cuts out a `CGImage` you already have. |

A photo with a dark or busy background has nothing to cut and is shown as it is.

## Buttons

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/play-button-dark.gif">
    <img src="Assets/play-button.gif" width="402" alt="The checkout button turns into a spinner and a check mark">
  </picture>
</p>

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

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/buttons-dark.png">
    <img src="Assets/buttons.png" width="402" alt="Buttons">
  </picture>
</p>

| Component | Use it for |
| --- | --- |
| `LoadingBottomButton` | The main action of a screen that takes time. The title rolls when a price in it changes. |
| `BottomButton` | The main action that happens at once. As wide as the screen. |
| `.buttonStyle(.capsule)`, `.circle` | Glass buttons for a Mac window or a toolbar. `.capsule(.contrast)` and `.capsule(.tint)` fill them, `.buttonLoading(_:)` shows a spinner. |
| `ActionPill` | A small action inside a card, with its own spinner. It is a label: wrap it in a `Button`. |
| `FavoriteButton` | The heart on a photo. |
| `ContactIcon` | A round call or message button. `isProminent` fills it with `tint`. |
| `TileIcon` | A small symbol on material in a tile's corner. |

## Chips and controls

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/controls-dark.png">
    <img src="Assets/controls.png" width="402" alt="Chips and controls">
  </picture>
</p>

```swift
FlowLayout {                                                            // wraps to the next line
    ForEach(colors) { color in
        Button { selection = color.id } label: {
            ChoiceChip(title: color.name, swatch: color.value, isSelected: selection == color.id)
        }
        .buttonStyle(.plain)
    }
}

QuantityStepper(value: stock, isChanged: stock != savedStock, onEnter: { isTyping = true }) { stock = $0 }

SwitchTile(title: "Visible in Catalog", detail: "Customers can see and buy it", isOn: $isVisible)
```

`QuantityStepper` calls `onEnter` on a tap on the number, to let the user type a large one.

## Forms

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/fields-dark.png">
    <img src="Assets/fields.png" width="402" alt="Form tiles">
  </picture>
</p>

`FieldTile` wraps any input with a title, a clear button and an error. It gets an outline while focused and shakes when `failedAttempts` grows and it still has an error. The other tiles are ready fields.

```swift
FieldTile(title: "Full name", error: nameError, isFocused: focus == .name, failedAttempts: attempts, onClear: { name = "" }) {
    TextField("John Doe", text: $name)
        .focused($focus, equals: .name)
}

InputTile(title: "SKU", text: $sku, prompt: "Optional", error: skuError)
    .textInputAutocapitalization(.characters)

MoneyTile(title: "Price", amount: $priceMinor, invalidMessage: "Enter a valid price.", format: editableText, parse: minorUnits)

DateTile(title: "Date of birth", date: $birthDate, prompt: "Select date") {
    $0.formatted(date: .abbreviated, time: .omitted)
}

PhotosPicker(selection: $item, matching: .images) {
    PhotoPickTile(title: "Choose Image", photo: picked, artwork: savedArtwork)
}
```

| `FieldTile` | Default | What it does |
| --- | --- | --- |
| `error` | `nil` | The text under the input |
| `isFocused` | `false` | Shows the outline and the clear button |
| `failedAttempts` | `0` | Increase it on a failed save to shake the tile |
| `style` | `.glass` | `.plain` for a gray fill |
| `cornerRadius` | `26` | Rounds the tile |
| `onClear` | `nil` | Without it there is no clear button |

## Checkout

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/receipt-dark.png">
    <img src="Assets/receipt.png" width="402" alt="Receipt">
  </picture>
</p>

`ReceiptCard` slides out from the top like paper from a printer.

```swift
ReceiptCard {
    ForEach(items) { item in
        ReceiptItemRow(title: item.title, detail: item.variant, amount: item.total, artwork: .url(item.photoURL))
    }
    ReceiptDivider()
    LabeledContent("Total", value: total).bold()
}
```

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/address-dark.png">
    <img src="Assets/address.png" width="402" alt="Addresses on map tiles">
  </picture>
</p>

`AddressTile` shows a snapshot, not a live map, so it is cheap in a list and doesn't take scroll gestures.

```swift
AddressTile(title: "Home", detail: "5th Avenue, 350", latitude: 40.7484, longitude: -73.9857)
    .frame(height: 160)

AddressTile(title: "Pickup", detail: "Wall Street, 11", latitude: 40.7069, longitude: -74.0113, pinSymbol: "bag.fill")

AddTile(title: "Add Address")
```

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/play-bag-dark.gif">
    <img src="Assets/play-bag.gif" width="402" alt="The purchase falls into a bag">
  </picture>
</p>

`PackingBag` is the screen after checkout: the first three products fall into a paper bag. It reports every moment, so you can add a sound or a haptic.

```swift
PackingBag(artworks: items.map { .url($0.photoURL) }, logo: Image(.logo)) { moment in
    switch moment {
    case .appeared: play(.whoosh)
    case .landed(let itemsLeft): play(itemsLeft == 0 ? .heavy : .light)
    case .packed: isPacked = true
    case .finished: play(.success)
    }
}
```

`PaperBag` is the bag alone, with any content inside.

## Orders

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/play-order-dark.gif">
    <img src="Assets/play-order.gif" width="402" alt="An order on its way">
  </picture>
</p>

`ActiveOrderCard` tells what is happening in one phrase, with a small map of the destination between the words. You write the phrase, so it can be in any language.

```swift
ActiveOrderCard(
    amount: "$1,124",
    step: 2,
    artwork: .url(phonePhoto),
    otherArtworks: [.url(teePhoto)],
    otherItemsCount: 1,
    latitude: 40.7484,
    longitude: -73.9857
) { map in
    Text("\(Text("Orbit X1 Pro").phraseAccent()) is on its way to \(map) \(Text("5th Avenue").phraseAccent())")
}
```

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/active-dark.png">
    <img src="Assets/active.png" width="402" alt="Active order, steps and items">
  </picture>
</p>

```swift
OrderSteps(step: 1)                                                                 // delivery
OrderSteps(symbols: ["checkmark", "shippingbox.fill", "house", "bag.fill"], step: 2)   // pickup

OrderItemCircles(artworks: artworks, itemsCount: 5)
```

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/orders-dark.png">
    <img src="Assets/orders.png" width="402" alt="Order cards and progress">
  </picture>
</p>

```swift
OrderCard(
    phrase: Text("Bringing you \(Text("Orbit X1 Pro").phraseAccent()) and 2 more"),
    detail: "$1,124 · Dec 23, 2026",
    number: "RA-7K2M9Q",
    step: 2,                            // nil for a finished order
    artwork: .url(photoURL),
    isMuted: false                      // true takes the color out, for a canceled order
)

StepProgressBar(step: 2)
StepLabels(titles: ["Placed", "Confirmed", "In Delivery", "Completed"], current: 2)
```

## Loyalty

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/loyalty-dark.png">
    <img src="Assets/loyalty.png" width="402" alt="Loyalty card and banners">
  </picture>
</p>

Put the card in a `TiltReader`: it leans, and the light moves over it with scrolling and with the phone in the hand.

```swift
TiltReader { tilt in
    LoyaltyCard(title: "Store", balance: balanceMinor, progress: 0.38, footer: "$3,100 to VIP", tilt: tilt) { $0.money() }
}
.frame(height: 190)

VipBanner(title: "Progress to VIP", detail: "Earn $5,000 to unlock VIP", progress: 0.4, value: "$3,000", valueCaption: "to go")
VipBanner(title: "VIP Member", detail: "Lifetime earned: $6,200")
```

`LinearGradient.gold` is available for your own gold parts.

## Navigation and sections

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/navigation-dark.png">
    <img src="Assets/navigation.png" width="402" alt="Tab bar, search and tabs">
  </picture>
</p>

`FloatingTabBar` is a glass capsule over the content. The user taps a tab or slides a finger along the bar, and it gets smaller while a page scrolls down.

On iPhone Duo pass `axis: .vertical` when the screen has a side safe area, and place the bar below the time.

```swift
@State private var tab = Tab.home
@State private var motion = TabBarMotion()

ZStack(alignment: .bottom) {
    TabView(selection: $tab) {
        HomeView()                                  // its ScrollView has .tracksTabBarScroll()
            .tag(Tab.home)
            .toolbarVisibility(.hidden, for: .tabBar)
        …
    }
    .environment(motion)

    FloatingTabBar(
        items: [
            TabBarItem(id: .home, title: "Home", icon: .home),
            TabBarItem(id: .cart, title: "Cart", icon: .symbol("bag"), badge: 3)
        ],
        selection: $tab,
        motion: motion
    )
}

GlassSearchBar(text: $query, prompt: "Search products")

TitleTabStrip(tabs: [TitleTab(id: "all", title: "All"), TitleTab(id: "flagship", title: "Flagship")], selectedID: tab) { tab = $0 }
```

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/sections-dark.png">
    <img src="Assets/sections.png" width="402" alt="Sections and the error state">
  </picture>
</p>

```swift
SectionStack(title: "New Arrivals", action: { openNewArrivals() }) {
    ProductRow(products)
}

SectionHeader(title: "Variants") {
    Button("Edit all") { editVariants() }
}

RetryView(title: "Failed to load orders", message: message, actionTitle: "Try Again") { reload() }
```

## Admin panel

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/admin-dark.png">
    <img src="Assets/admin.png" width="402" alt="Tiles of an admin panel">
  </picture>
</p>

```swift
RevenueTile(title: "7 days", detail: "8 orders", amount: 428_000, bars: bars) { $0.money() }

AdminTile(title: "Orders", detail: "3 new", isUrgent: true, artwork: .url(photoURL))
AdminCompactTile(title: "Customers", detail: "12 new")

StatTile(title: "Spent", value: "$14,280")
```

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/team-dark.png">
    <img src="Assets/team.png" width="402" alt="Orders, people and stock">
  </picture>
</p>

`AdminOrderCard` leaves its bottom trailing corner free for the next action.

```swift
AdminOrderCard(
    customer: "Alex Morgan",
    product: "Orbit X1 Pro",
    number: "RA-7K2M9Q",
    detail: "Delivery",
    amount: "$1,124",
    progress: .step(0),                 // or .finished("Canceled", tint: .red)
    artwork: .url(phonePhoto),
    otherArtworks: [.url(teePhoto)],    // round photos after the name
    otherItemsCount: 1
)
.overlay(alignment: .bottomTrailing) {
    Button { confirm() } label: { ActionPill(title: "Confirm", isLoading: isSaving) }
        .buttonStyle(.pressable)
        .padding(14)
}

PersonCard(name: "Alex Morgan", detail: "New York · 5 orders", value: "$1,240", badge: "VIP") {
    AvatarView(url: user.photoURL)
}

StockBadge(title: "2 pcs", level: .low)
```

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/sales-dark.png">
    <img src="Assets/sales.png" width="402" alt="Sales chart and shares">
  </picture>
</p>

Touch a bar of `SalesChartTile` to see that day's date and amount in the title. Give it the calendar of the store when customers are in other time zones.

```swift
SalesChartTile(title: "Sales", total: 428_000, days: days, calendar: storeCalendar) { $0.money() }

ShareRow(title: "Orbit X1 Pro", detail: "12 pcs", value: "$13,188", share: 0.75)
```

## Mac admin panel

Glass and outlined cards for a wide window. Point at a day of `SalesLineCard` or a part of `ShareDonutCard` to see its value.

```swift
MetricTile(title: "Revenue", systemImage: "chart.line.uptrend.xyaxis", value: 112_400, format: { $0.money() }, tint: .green)

SalesLineCard(title: "Daily revenue", days: days, calendar: storeCalendar, axisValue: { Double($0) / 100 }, formatDay: { $0.formatted(date: .abbreviated, time: .omitted) }) {
    $0.money()
}

ShareDonutCard(title: "Orders by status", totalTitle: "Total", items: [
    DonutShare(title: "New", count: 2, tint: .purple),
    DonutShare(title: "Completed", count: 5, tint: .green)
])

OrderMiniRow(title: "Alex Morgan", detail: "RA-7K2M9Q · Dec 23", amount: "$129", status: "New", tint: .purple)
```

`ProductCatalogCard`, `PromotionCard` and `OrderCalendarCard` are labels: wrap them in a `Button` with `.buttonStyle(.pressable)`. `SectionCatalogCard` opens on its own, because the chips under its picture have their own actions.

A table is built from lines that share the same `widths`:

```swift
AdminTableRows(rows: customers) { customer in
    AdminTableRowButton(selected: selection == customer.id) {
        selection = customer.id
    } onOpen: {
        open(customer)
    } content: {
        AdminTableColumns(widths: [0.6, 0.4], height: 44) { column in
            Text(column == 0 ? customer.name : customer.city)
        }
    }
}
```

An editor sheet has a preview with a summary on the side, a form and glass buttons. `EditorPage` is the same form as a page of the window.

```swift
EditorLayout(title: "Edit promo", error: model.error, saveTitle: "Save", cancelTitle: "Cancel", canSave: model.hasChanges, onSave: model.save) {
    CoverPreview()
} sidebar: {
    EditorSidebarSection(title: "Details") { EditorSummaryRow(title: "Code", value: "WEEKEND20") }
} content: {
    EditorSection(title: "General") {
        TextFieldRow(title: "Title", text: $title)
        NumberField(title: "Discount", text: $discount, unit: "%")
    }
}
```

`CardDetailPages` fades a catalog into the opened card and moves the `hero` view between them.

```swift
@State private var navigation = CardDetailNavigation<Product>()

CardDetailPages(navigation: navigation) { product, showsDetail in
    MovingPhoto(target: showsDetail ? .detail : .card(product.id), namespace: photos)
} catalog: {
    ProductsPage(onOpen: { navigation.open($0) })
} detail: { product in
    ProductPage(product: product, onClose: { navigation.close() })
}
```

| Component | Works on |
| --- | --- |
| `OrderCalendarCard`, `TintedOrderSurface`, `EditorLayout` and the other `Editor…` parts, `TextFieldRow`, `NumberField` | Mac |
| Everything else in this section | iPhone and Mac |

## Reviews and details

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/ratings-dark.png">
    <img src="Assets/ratings.png" width="402" alt="Ratings">
  </picture>
</p>

```swift
RatingDistribution(average: 4.7, starCounts: [0, 0, 0, 1, 2], caption: "3 reviews")    // from one star to five

StarPicker(rating: $rating)                    // tap for a wave, slide to lift the stars
StarPicker(rating: $rating, isSent: isSaved)   // gathers them into one star with a check mark
StarRating(rating: 4)
```

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/info-dark.png">
    <img src="Assets/info.png" width="402" alt="Rows with details">
  </picture>
</p>

A long value folds to `collapsedLineLimit` lines and unfolds with a tap.

```swift
StackedInfoRow(systemName: "tag.fill", label: "Promo code", value: "SUMMER")
StackedInfoRow(systemName: "text.alignleft", label: "Description", value: text, collapsedLineLimit: 2)

NoteTile(title: "Comment", text: "Call 10 minutes before")
```

## Cards, badges and pickers

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/basics-dark.png">
    <img src="Assets/basics.png" width="402" alt="ChipPicker, Badge and Card">
  </picture>
</p>

General parts that also fit a Mac window. Sizes follow `.controlSize`, colors follow `.tint`.

```swift
Card("Contacts") {                                                      // Liquid Glass
    Text("hello@example.com")
}

Card(.outlined) {                                                       // background with a thin border
    Text("$42,000").font(.title2.bold())
} header: {
    Text("Revenue")
    Spacer()
    Text("+12%")
}

photo
    .card(cornerRadius: 20)                                             // the surface alone, without padding

Badge("Available", systemImage: "checkmark")
    .tint(.green)

ChipPicker(Department.allCases, selection: $department) { department in
    Text(department.title)
}

Button { open(product) } label: { ProductPhoto(product: product) }
    .buttonStyle(.pressable)                                            // shrinks on press, grows a little under the pointer
```

| Component | Options |
| --- | --- |
| `Card` | `.glass` or `.outlined`, `cornerRadius: 16`, `padding: 16`, `spacing: 12` |
| `Badge` | `.tinted` or `.neutral`, `systemImage`, small, regular and large `.controlSize`, your own `.font` |
| `ChipPicker` | `.glass` or `.plain`, any `Hashable` options, small and regular `.controlSize`. Scrolls to the selected chip. |

## Messages and loading

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/feedback-dark.png">
    <img src="Assets/feedback.png" width="402" alt="Toast, skeleton, gold text and animated number">
  </picture>
</p>

Add the toast host once, then show messages from anywhere on the main actor. On iOS they stay above sheets and full-screen covers.

```swift
WindowGroup {
    ContentView()
        .toastHost()
}

Toast.shared.present("Saved", systemImage: "checkmark.circle.fill", tint: .green)

Toast.shared.present("Added to cart", systemImage: "checkmark.circle.fill", tint: .green, edge: .top,
                     action: ToastAction(title: "Go to cart") { openCart() })      // the whole toast is the button

OrderRow(order: order ?? .placeholder)
    .skeleton(isRedacted: order == nil)                                 // gray shapes with a light sweep
```

| `present` | Default | What it does |
| --- | --- | --- |
| `systemImage`, `tint` | `nil`, `.primary` | The symbol before the message and its color |
| `edge` | `.bottom` | Where the toast appears |
| `duration` | 1.5 s | How long it stays |
| `isDismissible` | `false` | Lets people swipe it toward its edge |
| `action` | `nil` | Runs on a tap, then the toast hides |

## Surfaces

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/surfaces-dark.png">
    <img src="Assets/surfaces.png" width="402" alt="Surfaces">
  </picture>
</p>

The backgrounds of the cards above, for your own ones.

```swift
Text("Audio")
    .frame(maxWidth: .infinity, minHeight: 130)
    .photoTile(alignment: .bottomTrailing) {                // gray tile, artwork behind the content
        CutoutImage(artwork: .url(photoURL))
    }

Text("Glass")
    .padding()
    .glassTile()                                            // Liquid Glass, best over GlowBackground

TiltReader { tilt in
    MemberCard()
        .background { SheenSurface(tilt: tilt) }            // black with moving light
}

Text("New York")
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
    .background { MapTileBackground(latitude: 40.758, longitude: -73.985, meters: 2_500) }
    .photoTile()
```

`GlowBackground(progress:)` fills the screen with two soft lights that drift as `progress` goes from 0 to 1.

## Motion and text

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Assets/motion-dark.png">
    <img src="Assets/motion.png" width="402" alt="Motion and text">
  </picture>
</p>

```swift
AnimatedNumberText(value: total) { $0.formatted(.currency(code: "USD")) }   // counts up, then rolls to new values

GoldText("RetailApp")                                                  // animated gold foil
    .font(.system(size: 36, weight: .bold, design: .serif))

Text("Your order is on its way")
    .textRenderer(RevealTextRenderer(progress: isShown ? 1 : 0))        // letter by letter
    .animation(.smooth(duration: 1), value: isShown)

TileView(tile)
    .fogEntrance(index: index, isShown: isShown)                        // tiles appear one after another

photo
    .transition(FogTransition())

Text("\(Text("Alex Morgan").phraseAccent()) is waiting for you to confirm the order.")
    .phraseStyle()

ParticleBurst(trigger: ordersPlaced)                                    // confetti
```

## Platforms

Everything builds for iOS and macOS. On a Mac the tilt of `TiltReader` stays at zero, and `DateTile` opens a calendar instead of wheels.

## Previews and tests

Every component has an Xcode Preview: open `Package.swift` in Xcode and use the canvas. The layout rules, the tab bar and the background removal have unit tests, which run on every push.

The products in the pictures are drawn in SwiftUI for this page.

## License

RetailUI is available under the MIT license. See [LICENSE](LICENSE). What changed between versions is in [CHANGELOG](CHANGELOG.md).
