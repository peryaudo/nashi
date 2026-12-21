// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_trait_union(_ r: Recorder) {
    let traits: [UIAccessibilityTraits] = [.none, .button, .link, .image, .searchField, .toggleButton, .keyboardKey, .staticText, .header, .tabBar, .summaryElement, .selected, .notEnabled, .adjustable, .allowsDirectInteraction, .updatesFrequently, .causesPageTurn, .playsSound, .startsMediaSession, .supportsZoom]
    r.record("combinedWithHeader", traits.map { $0.union(.header).rawValue })
    let pair: UIAccessibilityTraits = [.button, .selected]
    r.record("literal", pair.rawValue)
    r.record("bitwiseOr", UIAccessibilityTraits.button.rawValue | UIAccessibilityTraits.selected.rawValue)
}
