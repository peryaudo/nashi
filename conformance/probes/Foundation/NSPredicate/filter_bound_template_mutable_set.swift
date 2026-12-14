// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_filter_bound_template_mutable_set(_ r: Recorder) {
    let template = NSPredicate(format: "SELF < $limit")
    let predicate = template.withSubstitutionVariables(["limit": 4])
    let source = NSMutableSet(array: [7, 2, 4, 1, 5])
    source.filter(using: predicate)
    r.record("remaining", source.allObjects.compactMap { $0 as? Int }.sorted())
}
