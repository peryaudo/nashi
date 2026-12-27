<!-- SPDX-License-Identifier: Apache-2.0 -->
# Single-line field editing views

The simulator recording in `Tests/TextFieldsApp/recorded-trees.json` shows the
UIKit backing views of SwiftUI's single-line fields. In `launch`, the fields have
no public editing descendants. In `tap-name` and `type-name`, the descendants
in depth-first order include the tinted 2-point caret, two pairs of blue handle
parts under hidden ancestors, and two zero-size views, the second hidden.
The handle parts are a 2-point stem with zero height and a 16.5-point circular
knob. The caret is 22 points high in both stops. In `type-secret` the password
field has the same ordering with a 21-point caret. In `return-name` and
`return-mail` the views retain their frames and flags, with the caret and empty
views now under hidden ancestors.

The target keeps the overlay from the first successful focus through resignation.
The caret view uses the same measured text advance as the field draws with.
The overlay keeps its steady visibility while the field is focused and does not
intercept touches or supply accessibility elements.

Step 3 of the start scenario submits immediately after typing. The hidden
editing overlay retains the caret position after the newly typed text, with
the accessory to its left.

In `Tests/CaretReturnApp/recorded-trees.json`, typing settles before a tap on
the software keyboard's Done key. The `type` and `done` steps retain the
same 26-point caret frame and the same accessory frame, centered under the
caret. In `done`, both views are hidden through their ancestors and the app
shows the submitted text. This is the same frame retention used by the
target when a field resigns focus.

In `type-and-return` of the same recording, one action types the text and
submits. The submit callback sees the field unfocused, with the final caret
at (44.5, 4, 2, 26) and both accessories at (23.5, 33, 0, 0). The final
tree retains these frames. That accessory frame first appears in the edit
log for the second character and persists when the caret moves to the end
of the document. This separates accessory placement from caret placement
in that sequence. The logs do not establish which pending layouts determine
the retained accessory frame for other sequences.

## Public probe recordings

- `SwiftUI/TextFields/editing_views_by_font_size` records equal text and editing
  rectangles in rounded fields at custom font sizes 12, 19 and 31, through
  typing, a direct delegate Return, layout and resignation. The direct call
  keeps the field focused. The caret keeps its old position until layout and
  retains the updated position after resignation. In the rounded fields the
  caret is centered vertically in the text rectangle, rounded down to a whole point.

The `editing_views_*` goldens under `UIKit/UITextField` and
`SwiftUI/TextFields` list each public descendant in depth-first order. They
record its class, local and field-relative frames, background color, corner
radius, own hidden flag and visibility through its ancestors.

- `editing_views_through_return_and_refocus` records no editing descendants
  before focus. The seven descendants appear on focus, stay after resignation
  and return to view when focus returns. Resignation hides the caret and the
  accessory views through their ancestors.
- In `editing_views_of_field_through_done`, `editing_views_in_list_row`,
  `editing_views_of_secure_field_through_done` and
  `editing_views_of_secure_field_in_list_row`, invoking the backing field
  delegate's `textFieldShouldReturn` directly leaves focus and the overlay
  intact. The recordings of the app's keyboard Return end editing. In a list
  row the recorded field-relative lifecycle and ordering are the same.
- `editing_views_of_rounded_tinted_field` shows that the initial handle parts
  sit at the text rectangle's origin, which is inset in a bordered field. The
  caret has the field's tint, and inactive handles have their own blue.
  The start scenario's step 3 also records the inactive stems and knobs
  reporting that blue as their view tint under a field of a different tint.
- `editing_views_with_selection`, `editing_views_of_lined_tinted_selection`,
  `editing_views_of_field_with_selection` and
  `editing_views_of_secure_field_with_selection` show both handles during
  partial and full selection. The caret is hidden through its ancestor and
  retains its prior geometry. Each visible stem is two points wide with a
  one-point corner radius. The trailing knob moves below the stem and the
  leading knob stays above it. A custom tint colors the active handles. On
  collapse, the caret moves to the insertion position and the handle views
  retain their frames and colors under hidden ancestors.

The selection observations exercise `beginningOfDocument`,
`position(from:offset:)`, `textRange(from:to:)` and `selectedTextRange`
([UITextInput](https://developer.apple.com/documentation/uikit/uitextinput)).
The target resolves offsets in UTF-16 and uses grapheme boundaries for edits.
A replacement or backspace consumes a nonempty selection.

The target measures the run it draws, including the masked run for a secure
field. For a rounded SwiftUI field with a system font, it rounds the padded
line height up to a whole point and applies a 26-point minimum before clipping
to the text rectangle. With a custom font, it rounds each half of the padded
line out to a whole point about the whole-point center. A borderless SwiftUI field with a system font starts the
caret at the top of the text rectangle and uses the pixel-rounded padded line.
The target places the accessory at the caret's horizontal center and three
points below its whole-point bottom. The known gaps record exceptions.

## Caret and font metrics

The `editing_caret_*` probes under `SwiftUI/SystemFont` and `SwiftUI/TextFields`
ask for the public
[`caretRect(for:)`](https://developer.apple.com/documentation/uikit/uitextinput/caretrect(for:))
at both ends of the document, beside the text and editing rectangles, the
field's [`UIFont`](https://developer.apple.com/documentation/uikit/uifont) line
metrics, the display scale and the public descendants. They cover a rounded
field with the system font at 19, 20 and 21 points, a borderless one at 20 and
a rounded one with `BIZUDGothic-Regular` at 19. Each reads the focused empty
field, the field right after insertion, the laid-out field before a direct
delegate Return, right after it, after layout and after resignation.

`editing_caret_rounded_neighbors` records public caret rectangle heights of
24⅔ and 27 points at sizes 19 and 21, with view heights of 26 and 27 points.
`editing_caret_rounded_20` records 25⅔ points from the API and 26 points in
the view. `editing_caret_borderless_20` records 25⅔ points in both places.
`editing_caret_rounded_custom_font` records a font line height of 19, an API
rectangle height of 20⅔, and a view height of 22 points. The public caret
rectangle responds immediately to insertion, while the caret and accessory
views retain their previous frames until layout. A direct delegate Return
leaves focus intact in these recordings. After resignation the views retain
their last frames.

The API rectangle is measured from the text rectangle's origin in these
recordings. The target rounds the padded line up at the display scale and
centers it vertically in that rectangle, rounding the centered offset down
to a pixel. The visible view applies its own positioning and rounding to the
same text advance and font metrics.

## Not probed

Caret rectangles at intermediate UTF-16 positions, with a clipped or aligned
line, or with a position from another field. Record the API rectangle and
visible caret at the same position to distinguish their placement.

Selection positions in a surrogate pair or combining sequence, invalid or
foreign positions, selections across bidirectional text, and mutation while
unfocused. Record offsets, visible handles and the resulting text after
insertion or deletion to distinguish those cases.

## API inventory coverage

The refreshed selection probe reads both endpoints of `UITextRange` as well
as `isEmpty`. The two inventory compile probes record successful compilation
on the oracle. In the refreshed member probe, uncalled typed closures check
`didEndEditingReasonUserInfoKey` and the names `textDidBeginEditingNotification`,
`textDidChangeNotification` and `textDidEndEditingNotification`. Its golden
records only `compiled: true` and supplies no runtime values for those
properties.

The field declares the member signatures whose types are available and the
public names of the three editing message structs. The compile recordings do
not establish the bodies of the new operations, so the target traps if an
unimplemented operation is called. The declarations that need types from
other UIKit or QuartzCore areas are tracked in the
[UITextField known gaps](../../known-gaps/UIKit/UITextField.md).
