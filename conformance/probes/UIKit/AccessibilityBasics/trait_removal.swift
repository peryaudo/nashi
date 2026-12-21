// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_trait_removal(_ r: Recorder) {
    let traits: [UIAccessibilityTraits] = [.none, .button, .link, .image, .searchField, .toggleButton, .keyboardKey, .staticText, .header, .tabBar, .summaryElement, .selected, .notEnabled, .adjustable, .allowsDirectInteraction, .updatesFrequently, .causesPageTurn, .playsSound, .startsMediaSession, .supportsZoom]
    let all = traits.reduce(UIAccessibilityTraits.none) { $0.union($1) }
    r.record("remaining", traits.map { all.subtracting($0).rawValue })
}
