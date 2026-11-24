// SPDX-License-Identifier: Apache-2.0
// Intersection, difference, and symmetric difference.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_options_set_operations(_ r: Recorder) {
    typealias F = JSONEncoder.OutputFormatting

    let a: F = [.prettyPrinted, .sortedKeys]
    let b: F = [.sortedKeys, .withoutEscapingSlashes]
    r.record("intersection", a.intersection(b) == .sortedKeys)
    r.record("subtracting", a.subtracting(b) == .prettyPrinted)
    r.record("symmetricDifference", a.symmetricDifference(b) == [.prettyPrinted, .withoutEscapingSlashes])
    r.record("isSubset", F.sortedKeys.isSubset(of: a))
    r.record("isDisjoint", F.prettyPrinted.isDisjoint(with: b))
}
