// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AccessibilityModifiers_compile_trait_constants(_ r: Recorder) {
    let traits: [AccessibilityTraits] = [
        .allowsDirectInteraction,
        .causesPageTurn,
        .isButton,
        .isHeader,
        .isImage,
        .isKeyboardKey,
        .isLink,
        .isModal,
        .isSearchField,
        .isSelected,
        .isStaticText,
        .isSummaryElement,
        .isToggle,
        .playsSound,
        .startsMediaSession,
        .updatesFrequently,
        .isTabBar,
    ]
    r.record("count", traits.count)
}
