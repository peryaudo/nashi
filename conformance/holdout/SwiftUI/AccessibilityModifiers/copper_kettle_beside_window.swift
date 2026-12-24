// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AccessibilityModifiers_copper_kettle_beside_window(_ r: Recorder) {
    var traits: AccessibilityTraits = [.startsMediaSession, .causesPageTurn, .allowsDirectInteraction]
    r.record("startsContained", traits.contains(.causesPageTurn))
    r.record("inserted", traits.insert(.causesPageTurn).inserted)
    r.record("removed", traits.remove(.startsMediaSession) == .startsMediaSession)
    traits.formSymmetricDifference([.causesPageTurn, .isStaticText])
    r.record("result", traits == [.allowsDirectInteraction, .isStaticText])
    r.record("overlap", traits.intersection([.isStaticText, .isModal]) == .isStaticText)
    r.record("disjoint", traits.isDisjoint(with: [.isTabBar]))
    r.record("behaviorsDiffer", AccessibilityChildBehavior.contain != AccessibilityChildBehavior.ignore)
    r.record("behaviorSet", Set([AccessibilityChildBehavior.contain, .contain]).count)
}
