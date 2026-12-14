// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_assignment(_ r: Recorder) {
    r.record("before", true)
    let predicate = NSPredicate(format: "($v := 2) == 2")
    r.record("format", predicate.predicateFormat)
}
