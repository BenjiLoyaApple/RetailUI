# Changelog

## 0.7.1

- `ActiveOrderCard` shows two plain bars in place of its phrase while it's redacted, instead of a box for every letter.

## 0.7.0

- `textSymbols` draws your own symbol in place of a character the system font doesn't have yet, such as a new currency sign. Every component that shows a text value follows it.
- `SymbolText` and `Text(_:symbols:)` do the same in your own views, and the sign shrinks together with the digits.

## 0.6.6

- `ProductGrid` takes the number of `columns`, so an open iPhone Duo can show three cards in a row.

## 0.6.5

- `FloatingTabBar` takes an `axis`: a vertical bar stands on the side of the screen, below the time on iPhone Duo.

## 0.6.4

- `MapTileBackground`, and `AddressTile` and `CityTile` with it, draws a map as wide as the tile, so wide tiles on iPhone Duo have no empty edges.
- `BottomButton` keeps its title when iPhone Duo is folded or unfolded.

## 0.6.3

- Finished steps and lines of `OrderSteps` stay solid on Liquid Glass, as in `ActiveOrderCard`, instead of fading to gray.

## 0.6.2

- Fixes a crash in `OrderSteps` when SwiftUI evaluated its house animation off the main thread. `PackingBag`, `FieldTile` and `StarPicker` keyframes are safe off the main thread too.

## 0.6.1

- Long product names stay readable: `ActiveOrderCard` drops to a smaller type size and up to four lines, `OrderCard` shows up to four lines, `AdminOrderCard` wraps to a second line at the same card height.

## 0.6.0

- `StarPicker` hops through the chosen stars on a tap, lifts them under a sliding finger and throws sparks at the highest rating. New `size` and `isSent`, which gathers the stars into one big star with a check mark.

## 0.5.0

- Mac admin panel: `MetricTile`, `SalesLineCard`, `ShareDonutCard`, `OrderMiniRow`, `ProductCatalogCard`, `SectionCatalogCard`, `PromotionCard`, `CardCarousel`, `OrderCalendarCard`, `TintedOrderSurface`, `RatingSummaryPanel`, `DetailRow`, `AddressRow`, `AdminTableColumns`, `AdminTableRows`, `AdminTableRowButton`, `AdminTableDivider`, `RefreshButton`, `InspectorToggleButton`.
- Mac editors: `EditorLayout`, `EditorPage`, `EditorSection`, `EditorRow`, `EditorTextField`, `TextFieldRow`, `NumberField`, `EditorSidebarSection`, `EditorSummaryRow`.
- `CardDetailPages` replaces a catalog with an opened card and moves a photo between them.
- Added `.capsule` and `.circle` button styles with `.buttonLoading(_:)`, which were part of DesignKit.
- `StarRating` takes an `emptyTint`.

## 0.4.1

- The selected house and the highlight of `FloatingTabBar`, and the outline of `FieldTile`, no longer fade on Liquid Glass.

## 0.4.0

- No dependencies: RetailUI no longer needs DesignKit. If your app uses DesignKit through RetailUI, add it to the app itself.
- Added `Card`, `.card()`, `Badge`, `ChipPicker`, `.pressable`, `Toast`, `.skeleton()`, `AnimatedNumberText` and `GoldText`, which were part of DesignKit.
- Checks run on Intel Macs.

## 0.3.0

- `AdminOrderCard` shows the other products as round photos, has the order's number next to the progress and is taller.
- `OrderItemCircles` takes a `side`.

## 0.2.1

- `RevenueBar` and `SalesDay` let you read their values.

## 0.2.0

- Products: `ProductCard`, `CategoryCard`, `PriceLabel`, `ProductGrid`.
- Photos: `CutoutImage` and `ProductCutout`, which remove a light background.
- Checkout and orders: `ReceiptItemRow`, `AddressTile`, `AddTile`, `PackingBag`, `PaperBag`, `ActiveOrderCard`, `OrderCard`, `OrderSteps`, `OrderItemCircles`.
- Loyalty: `LoyaltyCard`, `VipBanner`, `LinearGradient.gold`.
- Navigation: `FloatingTabBar` with `TabBarMotion`, `GlassSearchBar`, `HomeGlyph`, `RetryView`.
- Forms: `InputTile`, `MoneyTile`, `DateTile`, `PhotoPickTile`.
- Admin: `RevenueTile`, `SalesChartTile`, `AdminTile`, `AdminCompactTile`, `AdminOrderCard`, `StockBadge`.
- Details: `StackedInfoRow`, `NoteTile`, `MapTileBackground`, `ActionPill`, `FavoriteButton`.
- README with a picture of every component and animations.

## 0.1.0

- Buttons: `LoadingBottomButton`, `BottomButton`, `ChoiceChip`, `QuantityStepper`, `ContactIcon`, `TileIcon`.
- Fields: `FieldTile`, `SwitchTile`.
- Surfaces: `.photoTile()`, `.glassTile()`, `SheenSurface`, `GlowBackground`, `ReceiptCard`.
- Layout: `BentoGrid`, `FlowLayout`, `TitleTabStrip`, `SectionStack`, `SectionHeader`.
- Motion and text: `.fog()`, `.fogEntrance()`, `FogTransition`, `ParticleBurst`, `TiltReader`, `RevealTextRenderer`, `.phraseStyle()`.
- Data: `StepProgressBar`, `StepLabels`, `ShareRow`, `StatTile`, `PersonCard`, `StarRating`, `StarPicker`, `RatingDistribution`.
