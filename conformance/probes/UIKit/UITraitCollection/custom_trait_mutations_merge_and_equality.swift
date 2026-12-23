// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private struct Level: UITraitDefinition { static let defaultValue = 0 }

@MainActor
func probe_UIKit_UITraitCollection_custom_trait_mutations_merge_and_equality(_ r: Recorder) {
    var before = -100
    var after = -100
    let made = UITraitCollection { traits in
        before = traits[Level.self]
        traits[Level.self] = 5
        after = traits[Level.self]
    }
    r.record("closure", [before, after])
    let other = UITraitCollection(Level.self, value: 9)
    r.record("merged", UITraitCollection(traitsFrom: [made, other])[Level.self])
    r.record("mergedWithDefault", UITraitCollection(traitsFrom: [made, UITraitCollection(Level.self, value: 0)])[Level.self])
    r.record("equalSame", made == UITraitCollection(Level.self, value: 5))
    r.record("equalOther", made == other)
    r.record("defaultEqualsEmpty", UITraitCollection(Level.self, value: 0) == UITraitCollection())
    r.record("contains", made.containsTraits(in: other))
    r.record("changed", other.changedTraits(from: made).map { $0.name })
}
