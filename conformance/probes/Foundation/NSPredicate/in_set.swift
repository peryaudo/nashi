// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_in_set(_ r: Recorder) {
    let predicate = NSPredicate(format: "a IN b")
    let objects: [Any?] = [["a": "v", "b": NSSet(array: ["v"])] as [String: Any], ["a": "k", "b": NSSet(array: ["v"])] as [String: Any]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
