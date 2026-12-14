// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_division(_ r: Recorder) {
    let predicate = NSPredicate(format: "7 / 2 == 3.5")
    let objects: [Any?] = [nil]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
