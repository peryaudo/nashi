// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AccessibilityModifiers_trait_set_operations(_ r: Recorder) {
    let a: AccessibilityTraits = [.isButton, .isHeader]
    let b: AccessibilityTraits = [.isHeader, .isLink]
    let none = AccessibilityTraits()
    r.record("union", a.union(b) == [.isButton, .isHeader, .isLink])
    r.record("intersection", a.intersection(b) == .isHeader)
    r.record("difference", a.symmetricDifference(b) == [.isButton, .isLink])
    r.record("subtracting", a.subtracting(b) == .isButton)
    r.record("emptyIsEmpty", none.isEmpty)
    r.record("emptyContainsButton", none.contains(.isButton))
    r.record("containsEmpty", a.contains(none))
    r.record("containsUnion", a.contains([.isButton, .isHeader]))
    r.record("containsPartial", a.contains([.isButton, .isLink]))
    r.record("orderIgnored", a == [.isHeader, .isButton])
    r.record("duplicates", AccessibilityTraits([.isLink, .isLink]) == .isLink)
}
