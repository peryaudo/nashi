// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_matches_keypath_count(_ r: Recorder) {
    let predicate = NSPredicate(format: "a.@count == 2")
    let objects: [Any?] = [["a": ["x", "y"]], ["a": ["x", "y", "z"]]]
    r.record("format", predicate.predicateFormat)
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
