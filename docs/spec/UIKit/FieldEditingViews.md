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
It keeps the existing steady visibility while the field is focused. The overlay
does not intercept touches or supply accessibility elements.

## Probes awaiting recordings

The `editing_views_*` probes under `conformance/probes/UIKit/UITextField/` and
`conformance/probes/SwiftUI/TextFields/` record each public descendant of a field
(class, depth-first place among the public ones, local and field-relative frame,
background color, corner radius, hidden flag, and visibility through all
ancestors). Their inputs are: a directly mounted field, a hosted `TextField` and
`SecureField`, alone and in a `List` row, before focus, focused and empty, after
typing, after return, after focus returns and after it is taken away; a selection
of some characters, of all, and collapsed again; and bordered, tinted directly
mounted fields with a test font at two sizes. They have no golden yet, so what
the simulator does at these inputs is open. A probe lists a view only when its
class is exactly one of a few public UIKit classes.

The selection probes use `UITextInput` members (`beginningOfDocument`,
`position(from:offset:)`, `textRange(from:to:)`, `selectedTextRange`,
https://developer.apple.com/documentation/uikit/uitextinput) that the target's
`UITextField` does not declare yet.
