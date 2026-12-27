<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps for UIKit/UITextField

- `editing_views_with_selection` records the two empty accessory views at field-relative y 8⅔ after
  inserting the text and while selecting it. The target puts them below the insertion line at y 33,
  as in `editing_views_through_return_and_refocus`, and keeps their placement during selection.
  A recording that varies the text and keyboard assistance independently, with the same font and
  field frame, could distinguish when the accessory anchor moves above the line.
- Review finding open, not verified against the oracle: `Sources/UIKit/UITextEntryTypes.swift`:284: `UITextField.selectedTextRange` read or set on a field that is not first responder (never focused, or after resigning) is unverified.
- Review finding open, not verified against the oracle: `Sources/UIKit/UITextField+Drawing.swift`:16: The colors of the caret and selection handles of a `UITextField`, `TextField` or `SecureField` with the default tint in the dark appearance are unverified.
- `compile_UITextField_inventory_members` and `compile_UITextField_inventory_conformances` name
  documented members, the `ViewMode` enum, the editing message types and protocols that the target
  does not declare. They fail to build on the target until those are declared.
