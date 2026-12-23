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
func probe_UIKit_UITraitCollection_mutations_values_before_set(_ r: Recorder) {
    var outside: [String: Any] = [:]
    var inside: [String: Any] = [:]
    let base = UITraitCollection(traitsFrom: [
        UITraitCollection(userInterfaceStyle: .dark),
        UITraitCollection(userInterfaceIdiom: .pad),
        UITraitCollection(displayScale: 1)
    ])
    base.performAsCurrent {
        let made = UITraitCollection { traits in
            inside = [
                "style": traits.userInterfaceStyle.rawValue,
                "idiom": traits.userInterfaceIdiom.rawValue,
                "scale": Double(traits.displayScale),
                "category": traits.preferredContentSizeCategory.rawValue
            ]
        }
        outside = core(made)
    }
    r.record("inside", inside)
    r.record("result", outside)
}
