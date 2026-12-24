// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AccessibilityModifiers_frosted_acorn_along_the_causeway(_ r: Recorder) {
    var traits: AccessibilityTraits = [.isSearchField, .isSummaryElement, .updatesFrequently]
    let result = traits.remove([.isSearchField, .isSummaryElement, .updatesFrequently])
    r.record("resultIsNil", result == nil)
    if let result { r.record("resultIsEmpty", result.isEmpty) }
    r.record("remainingIsEmpty", traits.isEmpty)
}
