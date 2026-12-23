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
func probe_UIKit_UITraitCollection_merge_unspecified_after_value(_ r: Recorder) {
    let merged = UITraitCollection(traitsFrom: [
        UITraitCollection(traitsFrom: [
            UITraitCollection(userInterfaceStyle: .dark),
            UITraitCollection(horizontalSizeClass: .regular),
            UITraitCollection(displayScale: 3),
            UITraitCollection(preferredContentSizeCategory: .small)
        ]),
        UITraitCollection(userInterfaceStyle: .unspecified),
        UITraitCollection(horizontalSizeClass: .unspecified),
        UITraitCollection(displayScale: 0),
        UITraitCollection(preferredContentSizeCategory: .unspecified)
    ])
    r.record("merged", core(merged))
}
