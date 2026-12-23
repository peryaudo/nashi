// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_frosted_lantern_estuary(_ r: Recorder) {
    let a = UITraitCollection(traitsFrom: [
        UITraitCollection(verticalSizeClass: .compact),
        UITraitCollection(preferredContentSizeCategory: .medium)
    ])
    let b = UITraitCollection { traits in
        traits.preferredContentSizeCategory = .medium
        traits.verticalSizeClass = .compact
    }
    let c = UITraitCollection(verticalSizeClass: .compact)
    r.record("same", [a == b, a.hash == b.hash, a === b])
    r.record("fewer", [a == c, c == a])
    r.record("contains", [a.containsTraits(in: c), c.containsTraits(in: a), a.containsTraits(in: b)])
    r.record("unspecified", c == UITraitCollection { $0.verticalSizeClass = .compact; $0.displayScale = 0 })
}
