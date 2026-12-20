<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/SignatureTypesInventory

## Types without a documentation page

These types stand behind declarations of SwiftUI symbols the first app uses. None has a page on developer.apple.com
(404, and no node in the SwiftUI navigation index, 2026-12-19). They have no entry in
`api-docs/SwiftUI.json`. What the pages state of them is in
[the memo](../../spec/SwiftUI/SignatureTypesInventory.md).

| Type | Where it is needed | Not documented |
|---|---|---|
| `_ConditionalContent` | result of `ViewBuilder.buildEither(first:)` and `buildEither(second:)`, whose pages name it with two generic arguments | kind, constraints, members, conformances |
| `_ViewModifier_Content` | the type behind `ViewModifier.Content`; the alias's page does not name it | the name itself, generic parameters, kind, members, conformances |
| `_FormatSpecifiable` | constraint of the generic `LocalizedStringKey.StringInterpolation.appendInterpolation(_:)`, whose page names it | requirements, refined protocols, conforming types |
| `_PreviewProvider` | protocol that `PreviewProvider` refines, whose page names it | requirements |

Open: whether Nashi may declare a public type that the documentation only names, or does not name
(PROMPT.md §2.1.1). ADR amendment 2026-12-20 on `SwiftUI/FirstAppDeclarations` leaves this to the human;
this file records the facts and does not decide.
