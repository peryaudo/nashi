// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_date(_ r: Recorder) {
    let bound = Date(timeIntervalSinceReferenceDate: 100)
    let predicate = NSPredicate(format: "a > %@", argumentArray: [bound])
    r.record("matches", [-1.0, 0, 1].map {
        predicate.evaluate(with: ["a": bound.addingTimeInterval($0)])
    })
}
