// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_unknown_option(_ r: Recorder) {
    r.record("before", true)
    let predicate = NSPredicate(format: "a ==[x] 'b'")
    r.record("format", predicate.predicateFormat)
}
