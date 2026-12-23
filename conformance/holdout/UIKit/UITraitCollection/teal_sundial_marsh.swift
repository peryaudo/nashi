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
func probe_UIKit_UITraitCollection_teal_sundial_marsh(_ r: Recorder) {
    let c = UITraitCollection { traits in
        traits.userInterfaceIdiom = .phone
        traits.layoutDirection = .rightToLeft
    }
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: c, requiringSecureCoding: true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: UITraitCollection.self, from: data)
        r.record("equal", decoded == c)
        r.record("traits", decoded.map { core($0) } ?? [:])
    } catch {
        r.record("failed", true)
    }
    let carried = c.imageConfiguration.traitCollection
    r.record("imageTraits", carried.map { core($0) } ?? [:])
}
