// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_kitchen_scale_readings(_ r: Recorder) {
    let predicate = NSPredicate(format: "grams == 4")
    let objects: [Any?] = [["grams": 3], ["grams": 4.5], ["grams": 4.0], ["grams": true]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
