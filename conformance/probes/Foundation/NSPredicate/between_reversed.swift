// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_between_reversed(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF BETWEEN {2, 1}")
    let objects: [Any?] = [1, 1.5, 2]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
