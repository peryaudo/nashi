// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_selector_names_parsed(_ r: Recorder) {
    let comparisons = [
        ("<", "2"), ("<=", "2"), (">", "2"), (">=", "2"),
        ("==", "'x'"), ("!=", "'x'"), ("MATCHES", "'x.*'"), ("LIKE", "'x*'"),
        ("BEGINSWITH", "'x'"), ("ENDSWITH", "'x'"), ("IN", "{1, 2}"),
        ("CONTAINS", "'x'"), ("BETWEEN", "{1, 2}"),
    ]
    for (operation, operand) in comparisons {
        let predicate = NSPredicate(format: "SELF " + operation + " " + operand) as! NSComparisonPredicate
        r.record(operation, predicate.customSelector.map(NSStringFromSelector))
    }
}
