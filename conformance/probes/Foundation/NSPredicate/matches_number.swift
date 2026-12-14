// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_matches_number(_ r: Recorder) {
    r.record("before", true)
    let predicate = NSPredicate(format: "SELF MATCHES '1'")
    let objects: [Any?] = ["1", "2"]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
