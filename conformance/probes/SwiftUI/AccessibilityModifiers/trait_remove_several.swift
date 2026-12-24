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

private func removal(
    _ r: Recorder, _ key: String, from original: AccessibilityTraits, _ argument: AccessibilityTraits,
    _ literals: [AccessibilityTraits]
) {
    var traits = original
    let result = traits.remove(argument)
    r.record(key + ".resultIsNil", result == nil)
    if let result { describe(r, key + ".result", result, literals) }
    describe(r, key + ".remaining", traits, literals)
    var inserted = traits
    inserted.insert(argument)
    describe(r, key + ".inserted", inserted, literals)
    var united = traits
    united.formUnion(argument)
    describe(r, key + ".united", united, literals)
}

@MainActor
func probe_SwiftUI_AccessibilityModifiers_trait_remove_several(_ r: Recorder) {
    removal(
        r, "all", from: [.isImage, .isModal, .isHeader], [.isImage, .isModal],
        [[.isImage, .isModal, .isHeader], [.isImage, .isModal], .isHeader, []])
    removal(
        r, "some", from: [.isImage, .isModal, .isHeader], [.isHeader, .isLink],
        [[.isImage, .isModal, .isHeader], [.isImage, .isModal], [.isHeader, .isLink], [.isImage, .isModal, .isHeader, .isLink], []])
}
