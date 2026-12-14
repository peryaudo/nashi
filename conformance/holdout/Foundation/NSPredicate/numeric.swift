// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_numeric(_ r: Recorder) {
    let predicate = NSPredicate(format: "a == 1")
    let objects: [Any?] = [["a": 0], ["a": 1.25], ["a": 1.0], ["a": false]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
