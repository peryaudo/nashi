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
func probe_SwiftUI_AccessibilityModifiers_trait_form_operations(_ r: Recorder) {
    let literals: [AccessibilityTraits] = [
        [.isImage, .isModal], [.isImage, .isModal, .isLink], .isImage, .isModal, [.isImage, .isLink], []
    ]
    var united: AccessibilityTraits = [.isImage, .isModal]
    united.formUnion([.isModal, .isLink])
    describe(r, "union", united, literals)
    var intersected: AccessibilityTraits = [.isImage, .isModal]
    intersected.formIntersection([.isModal, .isLink])
    describe(r, "intersection", intersected, literals)
    var differed: AccessibilityTraits = [.isImage, .isModal]
    differed.formSymmetricDifference([.isModal, .isLink])
    describe(r, "difference", differed, literals)
}
