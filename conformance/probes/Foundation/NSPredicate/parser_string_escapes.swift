// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_string_escapes(_ r: Recorder) {
    let formats = [
        "SELF == '\\n'",
        "SELF == '\\t'",
        "SELF == '\\\"'",
        "SELF == '\\''",
        "SELF == '\\\\'",
        "SELF == '\\101'",
        "SELF == '\\x41'",
        "SELF == 'A'",
    ]
    for (index, format) in formats.enumerated() {
        let predicate = NSPredicate(format: format)
        r.record("format" + String(index), predicate.predicateFormat)
    }
}
