// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_reordered_options(_ r: Recorder) {
    r.record("before", true)
    let predicate = NSPredicate(format: "a ==[dc] 'b'")
    r.record("format", predicate.predicateFormat)
}
