// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_argument_key_path(_ r: Recorder) {
    let predicate = NSPredicate(format: "%K == %@", argumentArray: ["inner.name", "target"])
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: ["inner": ["name": "target"]]))
}
