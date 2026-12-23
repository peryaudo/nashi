// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func core(_ c: UITraitCollection) -> [String: Any] {
    [
        "style": c.userInterfaceStyle.rawValue,
        "category": c.preferredContentSizeCategory.rawValue,
        "horizontal": c.horizontalSizeClass.rawValue,
        "vertical": c.verticalSizeClass.rawValue,
        "idiom": c.userInterfaceIdiom.rawValue,
        "scale": Double(c.displayScale),
        "contrast": c.accessibilityContrast.rawValue,
        "level": c.userInterfaceLevel.rawValue,
        "weight": c.legibilityWeight.rawValue,
        "gamut": c.displayGamut.rawValue,
        "direction": c.layoutDirection.rawValue,
        "appearance": c.activeAppearance.rawValue,
        "forceTouch": c.forceTouchCapability.rawValue
    ]
}

@MainActor
func probe_UIKit_UITraitCollection_lilac_cavern_ledger(_ r: Recorder) {
    r.record("first", core(UITraitCollection.current))
    let traits = UITraitCollection { $0.userInterfaceStyle = .dark; $0.userInterfaceIdiom = .pad }
    let saved = UITraitCollection.current
    UITraitCollection.current = traits
    r.record("set", core(UITraitCollection.current))
    r.record("identity", UITraitCollection.current === traits)
    UITraitCollection.current = saved
    r.record("restored", UITraitCollection.current == saved)
}
