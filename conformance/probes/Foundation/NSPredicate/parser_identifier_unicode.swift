// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_identifier_unicode(_ r: Recorder) {
    let predicate = NSPredicate(format: "%K == 1", argumentArray: ["a0061"])
    r.record("format", predicate.predicateFormat)
}
