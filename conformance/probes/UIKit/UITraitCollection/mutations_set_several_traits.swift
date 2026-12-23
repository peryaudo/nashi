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
func probe_UIKit_UITraitCollection_mutations_set_several_traits(_ r: Recorder) {
    let made = UITraitCollection { traits in
        traits.userInterfaceStyle = .dark
        traits.preferredContentSizeCategory = .extraLarge
        traits.horizontalSizeClass = .regular
        traits.verticalSizeClass = .compact
        traits.userInterfaceIdiom = .phone
        traits.displayScale = 2
        traits.layoutDirection = .rightToLeft
        traits.legibilityWeight = .bold
        traits.accessibilityContrast = .high
        traits.userInterfaceLevel = .base
        traits.displayGamut = .SRGB
        traits.activeAppearance = .active
        traits.forceTouchCapability = .unavailable
    }
    r.record("made", core(made))
}
