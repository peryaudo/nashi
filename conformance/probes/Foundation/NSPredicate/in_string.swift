// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_in_string(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF IN 'abc'")
    let objects: [Any?] = ["b", "z", ""]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
