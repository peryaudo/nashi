// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_in_dictionary(_ r: Recorder) {
    let predicate = NSPredicate(format: "a IN b")
    let objects: [Any?] = [["a": "k", "b": ["k": "v"]] as [String: Any], ["a": "v", "b": ["k": "v"]] as [String: Any]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
