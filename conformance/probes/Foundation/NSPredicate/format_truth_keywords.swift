// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_truth_keywords(_ r: Recorder) {
    let formats = [
        "TRUEPREDICATE",
        "FALSEPREDICATE",
        "truepredicate",
        "FalsePredicate",
    ]
    for (index, format) in formats.enumerated() {
        let predicate = NSPredicate(format: format)
        r.record("format" + String(index), predicate.predicateFormat)
        if index == 0 {
            r.record("description", predicate.description)
            r.record("debugDescription", predicate.debugDescription)
        }
    }
}
