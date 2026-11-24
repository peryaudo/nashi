// SPDX-License-Identifier: Apache-2.0
// Subset and superset relations of unions.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_options_subset_superset(_ r: Recorder) {
    typealias F = JSONEncoder.OutputFormatting

    let all: F = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
    let two: F = [.prettyPrinted, .withoutEscapingSlashes]
    r.record("isSuperset", all.isSuperset(of: two))
    r.record("isStrictSubset", two.isStrictSubset(of: all))
    r.record("emptyIsSubset", F().isSubset(of: two))
    r.record("intersectionWithEmpty", all.intersection([]).isEmpty)
}
