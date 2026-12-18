// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_orchard_crates_tally(_ r: Recorder) {
    let predicate = NSPredicate(format: "crates + 3 == 8")
    let objects: [Any?] = [["crates": 4], ["crates": 5.0], ["crates": -3]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
