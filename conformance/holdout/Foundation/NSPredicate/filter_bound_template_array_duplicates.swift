// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_filter_bound_template_array_duplicates(_ r: Recorder) {
    let template = NSPredicate(format: "SELF >= $minimum")
    let predicate = template.withSubstitutionVariables(["minimum": 0])
    let source = NSArray(array: [3, -2, 0, 1, 3, -1, 0])
    let result = source.filtered(using: predicate)
    r.record("remaining", result.compactMap { $0 as? Int })
}
