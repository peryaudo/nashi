// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_in(_ r: Recorder) {
    let formats = [
        "a IN {1, 2}",
        "a IN[c] {1, 2}",
        "a IN[d] {1, 2}",
        "a IN[cd] {1, 2}",
        "a IN[n] {1, 2}",
        "a in {1, 2}",
        "a In {1, 2}",
    ]
    for (index, format) in formats.enumerated() {
        let predicate = NSPredicate(format: format)
        r.record("format" + String(index), predicate.predicateFormat)
    }
}
