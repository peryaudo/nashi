// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_beginswith(_ r: Recorder) {
    let formats = [
        "a BEGINSWITH 'x'",
        "a BEGINSWITH[c] 'x'",
        "a BEGINSWITH[d] 'x'",
        "a BEGINSWITH[cd] 'x'",
        "a BEGINSWITH[n] 'x'",
        "a beginswith 'x'",
        "a Beginswith 'x'",
    ]
    for (index, format) in formats.enumerated() {
        let predicate = NSPredicate(format: format)
        r.record("format" + String(index), predicate.predicateFormat)
    }
}
