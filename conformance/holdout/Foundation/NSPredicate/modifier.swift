// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_modifier(_ r: Recorder) {
    let predicate = NSPredicate(format: "ANY a.b == 2")
    let objects: [Any?] = [["a": [["b": 2], ["b": 0]]], ["a": [["b": -1]]], ["a": [[String: Int]]()]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
