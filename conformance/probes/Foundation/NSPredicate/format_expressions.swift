// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_expressions(_ r: Recorder) {
    let formats = [
        "a + 1 == 1",
        "-a == 1",
        "a ** 2 == 1",
        "a * (b + c) == 1",
        "a.@count == 1",
        "a.@sum.b == 1",
        "a[FIRST] == 1",
        "a[LAST] == 1",
        "a[SIZE] == 1",
        "a[2] == 1",
        "sum({1, 2}) == 1",
        "FUNCTION(a, 'uppercaseString') == 1",
        "CAST('0', 'NSDate') == 1",
        "SUBQUERY(a, $x, $x.b == 1).@count == 1",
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
