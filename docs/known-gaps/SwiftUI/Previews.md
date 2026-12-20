<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Previews

The following public witnesses in `SwiftUI/FirstAppInventory` await `Text` from
`SwiftUI/Text` (including its declaration in `SwiftUI/FirstAppDeclarations`):

- `compile_ownership_macro_Preview`
- `compile_ownership_member_Preview_fixedLayout`

Both filtered public runs reported 0 PASS and 1 FAIL, with `no such module
SwiftUI` because `SwiftUI/FirstAppInventory` is still routed to the host runner.
They need the target runner when the declaration prerequisites are ready. The
headless compiler plugin handles both declaration macro forms. The target
integration test uses the declared `EmptyView` type and passed, running the
compiled client without running either preview.

The prerequisite view-body witnesses `compile_EmptyView_Body` and
`compile_Never_Body` also reported 0 PASS and 1 FAIL each on the host runner.
They have successful oracle goldens and await routing of the inventory area
with `SwiftUI/FirstAppDeclarations`. The extended target integration test
checks both metatypes and passed.
