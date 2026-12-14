// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_matches_aliased_equality(_ r: Recorder) {
    let predicate = NSPredicate(format: "a = 9")
    let objects: [Any?] = [["a": 8], ["a": 9]]
    r.record("format", predicate.predicateFormat)
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
