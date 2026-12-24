<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Image

What is left out of `docs/spec/SwiftUI/SymbolImages.md`.

## Names the table lacks

`Image(systemName:)` and `Label(_:systemImage:)` with one of these names trap with the name. They
are the names that the Swift sources of the pinned apps of `apps/` write and that have no fitting
icon in the set; the counts and how they were collected are in
[UIKit/UIImage](../UIKit/UIImage.md), "System icons without one in the set". Every other name that
`SystemIconTable` does not hold traps the same way unless the oracle records that Apple has no such
name.

| Name | As `systemName:` or `systemImage:` | All literals |
|---|---:|---:|
| `centsign.circle` | 0 | 4 |
| `app.connected.to.app.below.fill` | 0 | 3 |
| `pencil.tip.crop.circle` | 1 | 3 |
| `square.and.arrow.up.badge.clock` | 0 | 3 |
| `a.circle` | 0 | 2 |
| `centsign.circle.fill` | 0 | 2 |
| `dot` | 0 | 2 |
| `m.circle` | 0 | 2 |
| `pencil.tip.crop.circle.on` | 0 | 2 |
| `platter.filled.bottom.iphone` | 1 | 2 |
| `selection.pin.in.out` | 1 | 2 |
| `star.slash.fill` | 1 | 2 |
| `tortoise` | 0 | 2 |
| `alternatingcurrent` | 1 | 1 |
| `arrow.up.and.down.and.sparkles` | 0 | 1 |
| `arrow.up.heart` | 0 | 1 |
| `arrowtriangle.right.and.line.vertical.and.arrowtriangle.left.fill` | 1 | 1 |
| `arrowtriangle.up.circle` | 0 | 1 |
| `binoculars` | 0 | 1 |
| `burn` | 0 | 1 |
| `circle.dashed.inset.fill` | 0 | 1 |
| `circle.dotted.and.circle` | 0 | 1 |
| `coloncurrencysign.square.fill` | 1 | 1 |
| `d.square.fill` | 0 | 1 |
| `document.on.trash` | 0 | 1 |
| `drop.triangle.fill` | 1 | 1 |
| `eye.trianglebadge.exclamationmark` | 0 | 1 |
| `f.circle` | 0 | 1 |
| `f.square` | 0 | 1 |
| `firewall` | 0 | 1 |
| `fleuron` | 0 | 1 |
| `fossil.shell.fill` | 0 | 1 |
| `h.square.fill` | 1 | 1 |
| `heart.circle.fill` | 1 | 1 |
| `laptopcomputer.trianglebadge.exclamationmark` | 1 | 1 |
| `lock.app.dashed` | 0 | 1 |
| `m.square.fill` | 0 | 1 |
| `moon.circle.fill` | 1 | 1 |
| `newspaper.circle.fill` | 1 | 1 |
| `number.circle` | 1 | 1 |
| `person.2.crop.square.stack.fill` | 1 | 1 |
| `person.crop.circle.badge.moon` | 1 | 1 |
| `person.fill.questionmark` | 0 | 1 |
| `person.icloud` | 0 | 1 |
| `photo.badge.checkmark` | 0 | 1 |
| `photo.circle.fill` | 1 | 1 |
| `popcorn` | 0 | 1 |
| `rays` | 1 | 1 |
| `rectangle.portrait.center.inset.filled` | 0 | 1 |
| `shareplay` | 1 | 1 |
| `square.and.arrow.up.trianglebadge.exclamationmark` | 0 | 1 |
| `star.slash` | 0 | 1 |
| `sun.max.circle` | 1 | 1 |
| `sun.max.circle.fill` | 1 | 1 |
| `text.badge.star` | 1 | 1 |
| `text.page.slash` | 0 | 1 |
| `w.square.fill` | 0 | 1 |
| `xmark.seal` | 0 | 1 |
| `xmark.seal.fill` | 1 | 1 |

## Members outside the area

Declared, trapping with their names:

- `Image(systemName:variableValue:)`.
- `Label(title:icon:)`, `Label(_:image:)` with a string name.

In api-docs, not declared, since the types of their signatures do not exist in the target:

- `Label(_:image:)` with an `ImageResource` (three forms).
- `Label(_:)` of a `LabelStyleConfiguration`, an `ApplicationToken`, a `WebDomainToken` or an
  `ActivityCategoryToken`.

Not transcribed:

- Label styles: `labelStyle(_:)`, `LabelStyle` and its built-in styles,
  `labelIconToTitleSpacing(_:)`, `labelReservedIconWidth(_:)`.
- Symbol drawing: `symbolRenderingMode(_:)`, `symbolVariant(_:)`, `symbolEffect` and the other
  symbol modifiers; `Image.renderingMode(_:)`.
- Symbol image sets of the app's asset catalog.

## Public probes waiting on other members

Probes of `SwiftUI/SymbolImages` that name a member the target did not declare when they were
written (2026-12-23). They stay unedited until the member is there.

- `first_baseline_tall_symbol`, `first_baseline_flat_symbol`, `last_baseline_large_symbol`:
  `VerticalAlignment.firstTextBaseline` and `lastTextBaseline`.
- `resizable_fixed_size`: `View.fixedSize()`.
- `font_view_weight_modifier`: `View.fontWeight(_:)` and `View.bold()`.
- `accessibility_symbol_images`: the accessibility members of `NSObject`, through which elements
  that are not views are read.

## Drawing

Nashi draws similar icons (PROMPT.md §2.2 item 10, ADR-0299) with one layer.
