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
func probe_UIKit_UITraitCollection_merge_empty_and_single_element(_ r: Recorder) {
    let empty = UITraitCollection(traitsFrom: [])
    r.record("empty", core(empty))
    r.record("emptyEqualsInit", empty == UITraitCollection())
    let one = UITraitCollection(userInterfaceStyle: .light)
    let wrapped = UITraitCollection(traitsFrom: [one])
    r.record("single", core(wrapped))
    r.record("singleEquals", wrapped == one)
    r.record("singleIdentical", wrapped === one)
}
