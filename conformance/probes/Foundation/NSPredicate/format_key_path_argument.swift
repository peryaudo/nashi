// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_key_path_argument(_ r: Recorder) {
    let predicate = NSPredicate(format: "%K == %@", argumentArray: ["a.b", "leaf"])
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: ["a": ["b": "leaf"]]))
}
