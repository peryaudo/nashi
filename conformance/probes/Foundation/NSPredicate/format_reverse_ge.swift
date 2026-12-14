// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_reverse_ge(_ r: Recorder) {
    let formats = [
        "a => 1",
        "a =>[c] 1",
        "a =>[d] 1",
        "a =>[cd] 1",
        "a =>[n] 1",
    ]
    for (index, format) in formats.enumerated() {
        let predicate = NSPredicate(format: format)
        r.record("format" + String(index), predicate.predicateFormat)
    }
}
