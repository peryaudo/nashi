// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_substring(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF IN 'swift'")
    let objects: [Any?] = ["wif", "swi", "fast"]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
