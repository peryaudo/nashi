// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_filter_bound_template_ordered_set(_ r: Recorder) {
    let template = NSPredicate(format: "SELF >= $minimum")
    let bound = template.withSubstitutionVariables(["minimum": 3])
    let source = NSOrderedSet(array: [5, 1, 3, 2, 4])
    r.record("matches", source.filtered(using: bound).array as? [Int])
}
