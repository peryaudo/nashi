// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_math(_ r: Recorder) {
    let predicate = NSPredicate(format: "a + 1 == 3")
    let objects: [Any?] = [["a": 1], ["a": 2.0], ["a": -2]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
