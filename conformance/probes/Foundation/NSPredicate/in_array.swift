// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_in_array(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF IN {1, 2}")
    let objects: [Any?] = [1, 2, 3]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
