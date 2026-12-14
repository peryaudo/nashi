// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_compounds(_ r: Recorder) {
    let formats = [
        "a == 1 AND b == 2",
        "a == 1 && b == 2",
        "a == 1 OR b == 2",
        "a == 1 || b == 2",
        "NOT a == 1",
        "!(a == 1)",
        "(a == 1 OR b == 2) AND c == 3",
        "a == 1 OR b == 2 AND c == 3",
        "a == 1 aNd b == 2",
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
