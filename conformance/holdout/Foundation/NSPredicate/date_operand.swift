// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_date_operand(_ r: Recorder) {
    let bound = Date(timeIntervalSinceReferenceDate: 301)
    let predicate = NSPredicate(format: "a > %@", argumentArray: [bound])
    r.record("matches", [-2.0, 0, 2].map {
        predicate.evaluate(with: ["a": bound.addingTimeInterval($0)])
    })
}
