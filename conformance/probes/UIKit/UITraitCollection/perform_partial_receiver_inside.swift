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
func probe_UIKit_UITraitCollection_perform_partial_receiver_inside(_ r: Recorder) {
    let outer = UITraitCollection(traitsFrom: [
        UITraitCollection(userInterfaceIdiom: .pad),
        UITraitCollection(displayScale: 1),
        UITraitCollection(userInterfaceStyle: .light)
    ])
    let receiver = UITraitCollection(userInterfaceStyle: .dark)
    let saved = UITraitCollection.current
    defer { UITraitCollection.current = saved }
    UITraitCollection.current = outer
    var inside: [String: Any] = [:]
    var same = false
    var equal = false
    receiver.performAsCurrent {
        inside = core(UITraitCollection.current)
        same = UITraitCollection.current === receiver
        equal = UITraitCollection.current == receiver
    }
    r.record("inside", inside)
    r.record("sameObject", same)
    r.record("equalReceiver", equal)
    r.record("after", core(UITraitCollection.current))
    r.record("restoredObject", UITraitCollection.current === outer)
}
