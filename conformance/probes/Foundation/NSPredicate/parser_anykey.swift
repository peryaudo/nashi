// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_anykey(_ r: Recorder) {
    r.record("before", true)
    let predicate = NSPredicate(format: "ANYKEY == 'leaf'")
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: ["name": "leaf"]))
}
