<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/FormParts

The behavior this area covers is in [the memo](../../spec/SwiftUI/FormParts.md). The following is not covered, and none of it is declared by this
item. Pages read 2026-12-24, under https://developer.apple.com/documentation/swiftui.

## Members beside the item's goal

- `Toggle(_:image:isOn:)` with an `ImageResource` (key, string and resource titles): the target has no `ImageResource`.
- `Toggle`: the `sources:` initializers, those with an App Intent, and `init(_:)` for a `ToggleStyleConfiguration`.
- `toggleStyle(_:)` and the toggle styles (see [FormControls](FormControls.md)).
- `Form.init(_:)` for a `FormStyleConfiguration`, `formStyle(_:)`, `FormStyle` and its types.
- `LabeledContent.init(_:)` for a `LabeledContentStyleConfiguration`, `labeledContentStyle(_:)`, `LabeledContentStyle`, and `labelsHidden()`.
- `Section`: the initializers with a footer belong to `SwiftUI/ListStyling`; those with `isExpanded:` and `collapsible(_:)` are left out.

## Behavior not covered

- Selecting the text of a `LabeledContent` value.
- `LabeledContent` and `ContentUnavailableView` in a toolbar, and the forms' layouts in a regular width (iPad).
- The list modifiers applied to a `Form` (`SwiftUI/ListStyling`), and controls that are not this area's: pickers in other than the segmented
  style, and text fields.

## Not verified against the oracle

- `ContentUnavailableView(_:image:description:)` with an image set that exists: the probes' host holds no asset catalog.
- The wording of `search` and `search(text:)`: no public call reads it, so the probes record only its ink and a screenshot.
- A destructive `Button` in a form row: `Button(role:action:label:)` belongs to `SwiftUI/Buttons`.
- What a tap changes: the switch of a toggle, its row's title, and the buttons of a form row or of `ContentUnavailableView`.
