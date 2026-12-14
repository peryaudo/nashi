// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_wildcard(_ r: Recorder) {
    let predicate = NSPredicate(format: "a LIKE b")
    let objects: [Any?] = [["a": "north", "b": "n?r*"], ["a": "north", "b": "n??"], ["a": "", "b": "?"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
