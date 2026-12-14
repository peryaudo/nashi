// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_contains(_ r: Recorder) {
    let formats = [
        "a CONTAINS 'x'",
        "a CONTAINS[c] 'x'",
        "a CONTAINS[d] 'x'",
        "a CONTAINS[cd] 'x'",
        "a CONTAINS[n] 'x'",
        "a contains 'x'",
        "a Contains 'x'",
    ]
    for (index, format) in formats.enumerated() {
        let predicate = NSPredicate(format: format)
        r.record("format" + String(index), predicate.predicateFormat)
    }
}
