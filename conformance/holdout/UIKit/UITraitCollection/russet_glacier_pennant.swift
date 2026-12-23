// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_russet_glacier_pennant(_ r: Recorder) {
    let a = UITraitCollection(accessibilityContrast: .normal)
    let b = UITraitCollection { traits in
        traits.accessibilityContrast = .high
        traits.userInterfaceLevel = .elevated
        traits.displayScale = 1
    }
    r.record("changed", b.changedTraits(from: a).map { $0.name })
    r.record("fromNil", b.changedTraits(from: nil).map { $0.name })
    let copy = b.copy() as AnyObject
    r.record("copy", [copy === b, b.isEqual(copy)])
    r.record("description", [b.description.contains("Elevated"), b.description.contains("UITraitCollection")])
}
