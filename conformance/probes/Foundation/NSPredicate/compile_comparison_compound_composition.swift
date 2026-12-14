// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_comparison_compound_composition(_ r: Recorder) {
    let _: (NSExpression, NSExpression, NSPredicate) -> NSCompoundPredicate = { left, right, other in
        let comparison = NSComparisonPredicate(
            leftExpression: left, rightExpression: right,
            modifier: .direct, type: .equalTo, options: [])
        return NSCompoundPredicate(andPredicateWithSubpredicates: [comparison, other])
    }
    r.record("compiles", true)
}
