// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_unfinished_and(_ r: Recorder) {
    r.record("before", true)
    let predicate = NSPredicate(format: "a == 1 AND")
    r.record("format", predicate.predicateFormat)
}
