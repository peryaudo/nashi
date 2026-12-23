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
func probe_UIKit_UITraitCollection_maple_tundra_whisper(_ r: Recorder) {
    let saved = UITraitCollection.current
    defer { UITraitCollection.current = saved }
    UITraitCollection.current = UITraitCollection(traitsFrom: [
        UITraitCollection(preferredContentSizeCategory: .small),
        UITraitCollection(horizontalSizeClass: .regular)
    ])
    var inside: [String: Any] = [:]
    UITraitCollection(verticalSizeClass: .compact).performAsCurrent {
        inside = core(UITraitCollection.current)
    }
    r.record("inside", inside)
    r.record("after", core(UITraitCollection.current))
}
