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
func probe_UIKit_UITraitCollection_velvet_harbor_compass(_ r: Recorder) {
    r.record("classes", core(UITraitCollection(horizontalSizeClass: .regular)))
    r.record("lower", core(UITraitCollection(verticalSizeClass: .compact)))
    r.record("contrast", core(UITraitCollection(accessibilityContrast: .normal)))
    r.record("weight", core(UITraitCollection(legibilityWeight: .regular)))
    r.record("direction", core(UITraitCollection(layoutDirection: .leftToRight)))
    r.record("gamut", core(UITraitCollection(displayGamut: .SRGB)))
}
