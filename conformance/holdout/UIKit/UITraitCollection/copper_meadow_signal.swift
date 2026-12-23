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
func probe_UIKit_UITraitCollection_copper_meadow_signal(_ r: Recorder) {
    let base = UITraitCollection { traits in
        traits.userInterfaceIdiom = .pad
        traits.preferredContentSizeCategory = .medium
    }
    let next = base.modifyingTraits { traits in
        traits.preferredContentSizeCategory = .unspecified
        traits.layoutDirection = .leftToRight
    }
    r.record("base", core(base))
    r.record("next", core(next))
    r.record("equal", base == next)
}
