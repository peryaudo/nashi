// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_excess_arguments(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == %@", argumentArray: [3, 5])
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: 3))
}
