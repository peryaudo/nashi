<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/KeyboardSafeArea

- Review finding open, not verified against the oracle: `docs/spec/SwiftUI/KeyboardSafeArea.md`:58: `View.background(_:ignoresSafeAreaEdges:)` with a color style while the software keyboard is up: whether the background extends under the keyboard is not verified.
- Review finding open, not verified against the oracle: `docs/spec/SwiftUI/KeyboardSafeArea.md`:66: `GeometryProxy.safeAreaInsets` for `.ignoresSafeArea(.container).ignoresSafeArea(.keyboard)` while the keyboard is up: the bottom inset is not verified.
