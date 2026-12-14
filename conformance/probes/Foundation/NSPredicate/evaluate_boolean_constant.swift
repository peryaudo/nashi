// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_boolean_constant(_ r: Recorder) {
    let objects: [Any?] = [nil, NSNull(), "text", 0]
    for value in [true, false] {
        let predicate = NSPredicate(value: value)
        r.record(String(value), objects.map { predicate.evaluate(with: $0) })
    }
}
