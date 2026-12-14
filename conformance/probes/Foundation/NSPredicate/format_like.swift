// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_like(_ r: Recorder) {
    let formats = [
        "a LIKE 'x*'",
        "a LIKE[c] 'x*'",
        "a LIKE[d] 'x*'",
        "a LIKE[cd] 'x*'",
        "a LIKE[n] 'x*'",
        "a like 'x*'",
        "a Like 'x*'",
    ]
    for (index, format) in formats.enumerated() {
        let predicate = NSPredicate(format: format)
        r.record("format" + String(index), predicate.predicateFormat)
    }
}
