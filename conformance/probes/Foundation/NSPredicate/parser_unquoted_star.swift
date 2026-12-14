// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_unquoted_star(_ r: Recorder) {
    r.record("before", true)
    let predicate = NSPredicate(format: "SELF like[c] %@*", argumentArray: ["a"])
    r.record("format", predicate.predicateFormat)
}
