// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_indigo_quarry_sparrow(_ r: Recorder) {
    let dim = UITraitCollection(traitsFrom: [
        UITraitCollection(userInterfaceStyle: .dark),
        UITraitCollection(accessibilityContrast: .high)
    ])
    let plain = UITraitCollection(userInterfaceStyle: .dark)
    r.record("contrastAdded", dim.hasDifferentColorAppearance(comparedTo: plain))
    r.record("categoryAdded", plain.hasDifferentColorAppearance(comparedTo: plain.modifyingTraits { $0.preferredContentSizeCategory = .small }))
    r.record("nil", dim.hasDifferentColorAppearance(comparedTo: nil))
    r.record("empty", plain.hasDifferentColorAppearance(comparedTo: UITraitCollection()))
}
