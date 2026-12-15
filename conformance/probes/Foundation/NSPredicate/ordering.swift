// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_ordering(_ r: Recorder) {
    let predicate = NSPredicate(format: "a < 2")
    let objects: [Any?] = [["a": -3], ["a": 2.25]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
