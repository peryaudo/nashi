// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_number_equality(_ r: Recorder) {
    let predicate = NSPredicate(format: "a == 1")
    let objects: [Any?] = [["a": 1], ["a": 1.0], ["a": true], ["a": "1"], ["a": NSDecimalNumber(string: "1")]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
