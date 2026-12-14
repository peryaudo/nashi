// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_missing_arguments(_ r: Recorder) {
    r.record("before", true)
    let predicate = NSPredicate(format: "SELF == %@", argumentArray: [7])
    r.record("format", predicate.predicateFormat)
}
