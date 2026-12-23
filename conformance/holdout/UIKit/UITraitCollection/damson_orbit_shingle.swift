// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private enum Rank: Int { case lower = 10, upper = 20 }
private struct Grade: UITraitDefinition { static let defaultValue = Rank.lower }

@MainActor
func probe_UIKit_UITraitCollection_damson_orbit_shingle(_ r: Recorder) {
    let c = UITraitCollection(Grade.self, value: .upper)
    r.record("read", c[Grade.self].rawValue)
    r.record("empty", UITraitCollection()[Grade.self].rawValue)
    r.record("replaced", c.replacing(Grade.self, value: .lower)[Grade.self].rawValue)
    r.record("equalDefault", c.replacing(Grade.self, value: .lower) == UITraitCollection())
    r.record("differs", c.hasDifferentColorAppearance(comparedTo: UITraitCollection()))
}
