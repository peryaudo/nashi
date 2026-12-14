// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_values(_ r: Recorder) {
    let formats = [
        "SELF == 'a\"b'",
        "SELF == \"a'b\"",
        "SELF == 'a\\\\b'",
        "SELF == 'a\\nb'",
        "SELF == 'été'",
        "SELF == 1",
        "SELF == -1",
        "SELF == 1.5",
        "SELF == 9.2e-5",
        "SELF == 0x1F",
        "SELF == 0o17",
        "SELF == 0b101",
        "SELF == YES",
        "SELF == NO",
        "SELF == TRUE",
        "SELF == FALSE",
        "SELF == nil",
        "SELF == NULL",
        "SELF == $VAR",
        "#and == 1",
    ]
    for (index, format) in formats.enumerated() {
        let predicate = NSPredicate(format: format)
        r.record("format" + String(index), predicate.predicateFormat)
        if index == 0 {
            r.record("description", predicate.description)
            r.record("debugDescription", predicate.debugDescription)
        }
    }
}
