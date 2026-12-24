// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AccessibilityModifiers_trait_remove_all_members(_ r: Recorder) {
    var traits: AccessibilityTraits = [.isImage, .isModal]
    let result = traits.remove([.isImage, .isModal])
    r.record("resultIsNil", result == nil)
    if let result { r.record("resultIsEmpty", result.isEmpty) }
    r.record("remainingIsEmpty", traits.isEmpty)
}
