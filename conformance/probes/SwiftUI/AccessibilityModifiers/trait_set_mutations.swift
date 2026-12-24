// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AccessibilityModifiers_trait_set_mutations(_ r: Recorder) {
    var traits = AccessibilityTraits()
    let first = traits.insert(.isImage)
    r.record("firstInserted", first.inserted)
    r.record("firstMember", first.memberAfterInsert == .isImage)
    let second = traits.insert(.isImage)
    r.record("secondInserted", second.inserted)
    r.record("updateExisting", traits.update(with: .isImage) == .isImage)
    r.record("updateNewIsNil", traits.update(with: .isModal) == nil)
    r.record("removeMissingIsNil", traits.remove(.isLink) == nil)
    r.record("removeExisting", traits.remove(.isImage) == .isImage)
    r.record("remaining", traits == .isModal)
    traits.formUnion([.playsSound, .isToggle])
    r.record("afterUnion", traits == [.isModal, .playsSound, .isToggle])
    traits.formIntersection([.playsSound, .isModal, .isTabBar])
    r.record("afterIntersection", traits == [.isModal, .playsSound])
    traits.formSymmetricDifference([.isModal, .isTabBar])
    r.record("afterDifference", traits == [.playsSound, .isTabBar])
}
