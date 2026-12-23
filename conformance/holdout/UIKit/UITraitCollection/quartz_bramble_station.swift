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
func probe_UIKit_UITraitCollection_quartz_bramble_station(_ r: Recorder) {
    let empty = UITraitCollection(traitsFrom: [UITraitCollection(), UITraitCollection()])
    r.record("equal", empty == UITraitCollection())
    r.record("traits", core(empty))
    r.record("containsUnspecified", UITraitCollection(displayScale: 2).containsTraits(in: UITraitCollection(preferredContentSizeCategory: .unspecified)))
    r.record("containsSize", UITraitCollection(horizontalSizeClass: .regular).containsTraits(in: UITraitCollection(horizontalSizeClass: .compact)))
}
