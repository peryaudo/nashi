// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_dictionary_in(_ r: Recorder) {
    let predicate = NSPredicate(format: "a IN b")
    let objects: [Any?] = [["a": "west", "b": ["west": "east"]] as [String: Any], ["a": "east", "b": ["west": "east"]] as [String: Any]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
