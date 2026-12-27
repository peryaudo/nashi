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

## Not probed

Select part and then all of the text in a directly mounted `UITextField`,
a hosted `TextField` and a hosted `SecureField`. Record the public descendants,
their local and field-relative frames, colors, corner radii and effective
visibility. Record these same values before and after resigning and reacquiring
focus with a `TextField` in a list row, and in an empty directly mounted
`UITextField` with a border and a custom font. These inputs would settle what
changes with selection, which geometry applies outside the recorded default
hosted style, and what survives reacquisition.
