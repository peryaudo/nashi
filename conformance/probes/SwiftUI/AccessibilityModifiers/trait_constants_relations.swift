// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AccessibilityModifiers_trait_constants_relations(_ r: Recorder) {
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
    var equalPairs: [[Int]] = []
    var containingPairs: [[Int]] = []
    var emptyOnes: [Int] = []
    for (i, a) in traits.enumerated() {
        if a.isEmpty { emptyOnes.append(i) }
        for (j, b) in traits.enumerated() where i != j {
            if i < j && a == b { equalPairs.append([i, j]) }
            if a.isSuperset(of: b) { containingPairs.append([i, j]) }
        }
    }
    r.record("equalPairs", equalPairs)
    r.record("containingPairs", containingPairs)
    r.record("empty", emptyOnes)
}
