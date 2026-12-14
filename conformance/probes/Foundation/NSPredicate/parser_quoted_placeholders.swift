// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_quoted_placeholders(_ r: Recorder) {
    let formats = [
        "SELF == '%@'",
        "SELF == '$v'",
        "SELF == '%%'",
    ]
    for (index, format) in formats.enumerated() {
        let predicate = NSPredicate(format: format)
        r.record("format" + String(index), predicate.predicateFormat)
    }
}
