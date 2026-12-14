// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_filter_bound_template_array_order(_ r: Recorder) {
    let template = NSPredicate(format: "SELF >= $minimum")
    let predicate = template.withSubstitutionVariables(["minimum": 4])
    let source = NSArray(array: [7, 2, 4, 7, 1, 5])
    let result = source.filtered(using: predicate)
    r.record("remaining", result.compactMap { $0 as? Int })
}
