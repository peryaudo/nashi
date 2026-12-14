// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variables_implicit(_ r: Recorder) {
    r.record("before", true)
    let predicate = NSPredicate(format: "a == $v")
    let objects: [Any?] = [["a": 1]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
