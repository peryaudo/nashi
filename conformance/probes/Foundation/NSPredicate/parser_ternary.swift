// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_ternary(_ r: Recorder) {
    r.record("before", true)
    let predicate = NSPredicate(format: "TERNARY(a == 1, 'x', 'y') == 'x'")
    r.record("format", predicate.predicateFormat)
}
