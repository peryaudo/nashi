<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/WitnessInventory

## Witnesses without an entry

None for lack of a listed conformance: the pages of all the conforming types were read on 2026-12-19
and list each conformance the 67 names need. They are tabled in
[the memo](../../spec/SwiftUI/WitnessInventory.md).

None is recorded for a compile probe that does not build on the oracle; the oracle had not run when this
file was written.

## A result type without a documentation page

`Shape.body` has a page (https://developer.apple.com/documentation/swiftui/view/body-44706), which gives
its result as `_ShapeView<Self, ForegroundStyle>`. `_ShapeView` has no page: 404, and no node in the
SwiftUI navigation index. Its kind, constraints, members and conformances are not documented, and it has no entry.
The entry of `Shape.body` quotes the signature of the page; its compile probe names the
result as `S.Body`. A declaration on the target that uses a documented type in its place differs from the entry.

## Known only as the requirement's declaration

For the entries whose `note` says that the member has no page of its own, the isolation of the member, the
type behind `Body` and `InsetShape`, and whether the type declares the member or takes a default
implementation are not documented. The memo's U1 to U4 state what probes can settle.

## Linux results

Nashi's `SwiftUI` module does not declare these types yet. The probes of this area wait for
`SwiftUI/FirstAppDeclarations`, as do those of [SwiftUI/FirstAppInventory](FirstAppInventory.md).
