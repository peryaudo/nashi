// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_greenhouse_vent_controls(_ r: Recorder) {
    let predicate = NSPredicate(format: "a == 5 OR b == 6 AND c == 7")
    let objects: [Any?] = [["a": 5, "b": 0, "c": 0], ["a": 0, "b": 6, "c": 7], ["a": 0, "b": 6, "c": 0]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
