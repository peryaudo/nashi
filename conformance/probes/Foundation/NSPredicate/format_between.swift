// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_between(_ r: Recorder) {
    let formats = [
        "a BETWEEN {1, 2}",
        "a BETWEEN[c] {1, 2}",
        "a BETWEEN[d] {1, 2}",
        "a BETWEEN[cd] {1, 2}",
        "a BETWEEN[n] {1, 2}",
        "a between {1, 2}",
        "a Between {1, 2}",
    ]
    for (index, format) in formats.enumerated() {
        let predicate = NSPredicate(format: format)
        r.record("format" + String(index), predicate.predicateFormat)
    }
}
