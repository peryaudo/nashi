// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_endswith(_ r: Recorder) {
    let formats = [
        "a ENDSWITH 'x'",
        "a ENDSWITH[c] 'x'",
        "a ENDSWITH[d] 'x'",
        "a ENDSWITH[cd] 'x'",
        "a ENDSWITH[n] 'x'",
        "a endswith 'x'",
        "a Endswith 'x'",
    ]
    for (index, format) in formats.enumerated() {
        let predicate = NSPredicate(format: format)
        r.record("format" + String(index), predicate.predicateFormat)
    }
}
