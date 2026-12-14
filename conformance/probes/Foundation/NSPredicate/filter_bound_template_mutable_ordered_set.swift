// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_filter_bound_template_mutable_ordered_set(_ r: Recorder) {
    let template = NSPredicate(format: "SELF >= $minimum")
    let bound = template.withSubstitutionVariables(["minimum": 3])
    let source = NSMutableOrderedSet(array: [5, 1, 3, 2, 4])
    source.filter(using: bound)
    r.record("matches", source.array as? [Int])
}
