// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variadic_key(_ r: Recorder) {
    let predicate = NSPredicate(format: "%K == 'tag'", "label" as NSString)
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: ["label": "tag"]))
}
