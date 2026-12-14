// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_matches(_ r: Recorder) {
    let formats = [
        "a MATCHES 'x.*'",
        "a MATCHES[c] 'x.*'",
        "a MATCHES[d] 'x.*'",
        "a MATCHES[cd] 'x.*'",
        "a MATCHES[n] 'x.*'",
        "a matches 'x.*'",
        "a Matches 'x.*'",
    ]
    for (index, format) in formats.enumerated() {
        let predicate = NSPredicate(format: format)
        r.record("format" + String(index), predicate.predicateFormat)
    }
}
