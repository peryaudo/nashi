<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/KeyboardSafeArea

- Review finding open, not verified against the oracle: `docs/spec/SwiftUI/KeyboardSafeArea.md`:51: `View.background(_:ignoresSafeAreaEdges:)` with a color style while the software keyboard is up: whether the background extends under the keyboard is not verified.
- Review finding open, not verified against the oracle: `docs/spec/SwiftUI/KeyboardSafeArea.md`:53: `List` and `NavigationStack` while the keyboard is up for a field other than the search field: the list's frame and bottom content inset and the stack's content area are not verified.
- Review finding open, not verified against the oracle: `docs/spec/SwiftUI/KeyboardSafeArea.md`:59: `GeometryProxy.safeAreaInsets` for `.ignoresSafeArea(.container).ignoresSafeArea(.keyboard)` while the keyboard is up: the bottom inset is not verified.
