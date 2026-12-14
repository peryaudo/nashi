// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_matches_not(_ r: Recorder) {
    let predicate = NSPredicate(format: "!(a == 4)")
    let objects: [Any?] = [["a": 4], ["a": 8]]
    r.record("format", predicate.predicateFormat)
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
