// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_number_order(_ r: Recorder) {
    let predicate = NSPredicate(format: "a < 2")
    let objects: [Any?] = [["a": 1], ["a": 1.5], ["a": 2], ["a": 3]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
