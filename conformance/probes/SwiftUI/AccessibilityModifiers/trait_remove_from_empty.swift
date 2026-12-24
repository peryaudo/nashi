// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AccessibilityModifiers_trait_remove_from_empty(_ r: Recorder) {
    var traits: AccessibilityTraits = []
    let result = traits.remove(.isImage)
    r.record("resultIsNil", result == nil)
    if let result { r.record("resultIsEmpty", result.isEmpty) }
    r.record("remainingIsEmpty", traits.isEmpty)
}
