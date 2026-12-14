// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_power(_ r: Recorder) {
    let predicate = NSPredicate(format: "2 ** 10 == 1024")
    let objects: [Any?] = [nil]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
