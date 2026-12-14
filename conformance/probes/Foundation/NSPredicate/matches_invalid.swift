// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_matches_invalid(_ r: Recorder) {
    r.record("before", true)
    let predicate = NSPredicate(format: "SELF MATCHES '(abc)'")
    let objects: [Any?] = ["abc"]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
