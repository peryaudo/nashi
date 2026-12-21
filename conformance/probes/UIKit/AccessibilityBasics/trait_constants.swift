// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_trait_constants(_ r: Recorder) {
    let traits: [UIAccessibilityTraits] = [.none, .button, .link, .image, .searchField, .toggleButton, .keyboardKey, .staticText, .header, .tabBar, .summaryElement, .selected, .notEnabled, .adjustable, .allowsDirectInteraction, .updatesFrequently, .causesPageTurn, .playsSound, .startsMediaSession, .supportsZoom]
    r.record("rawValues", traits.map { $0.rawValue })
}
