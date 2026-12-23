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
func probe_UIKit_UITraitCollection_current_set_reads_back(_ r: Recorder) {
    let saved = UITraitCollection.current
    defer { UITraitCollection.current = saved }
    let partial = UITraitCollection(userInterfaceStyle: .dark)
    UITraitCollection.current = partial
    let read = UITraitCollection.current
    r.record("sameObject", read === partial)
    r.record("equal", read == partial)
    r.record("traits", core(read))
    UITraitCollection.current = UITraitCollection()
    r.record("emptyTraits", core(UITraitCollection.current))
}
