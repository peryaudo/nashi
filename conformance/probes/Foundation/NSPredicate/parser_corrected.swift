// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_corrected(_ r: Recorder) {
    let formats = [
        "a == 1",
        "a == 1 AND b == 2",
        "(a == 1)",
        "a == 'x'",
        "SELF like[c] 'a*'",
        "a ==[cd] 'b'",
    ]
    for (index, format) in formats.enumerated() {
        let predicate = NSPredicate(format: format)
        r.record("format" + String(index), predicate.predicateFormat)
    }
}
