// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_harbor_tide_marks(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF BETWEEN {2, 5}")
    let objects: [Any?] = [1, 2, 4, 5, 6]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
