// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

// Records the members among the seventeen constants, emptiness, and equality with each literal.
private func describe(_ r: Recorder, _ key: String, _ value: AccessibilityTraits, _ literals: [AccessibilityTraits]) {
    let constants: [AccessibilityTraits] = [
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
    r.record(key + ".contains", constants.indices.filter { value.contains(constants[$0]) })
    r.record(key + ".isEmpty", value.isEmpty)
    r.record(key + ".equals", literals.map { value == $0 })
}

@MainActor
func probe_SwiftUI_AccessibilityModifiers_trait_update_partial(_ r: Recorder) {
    var traits: AccessibilityTraits = [.isImage, .isModal]
    let literals: [AccessibilityTraits] = [[.isImage, .isModal], [.isImage, .isModal, .isLink], [.isModal, .isLink], .isImage, .isModal, []]
    let result = traits.update(with: [.isModal, .isLink])
    r.record("resultIsNil", result == nil)
    if let result { describe(r, "result", result, literals) }
    describe(r, "value", traits, literals)
}
