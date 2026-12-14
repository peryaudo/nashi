// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_null_key_1(_ r: Recorder) {
    let predicate = NSPredicate(format: "a != nil")
    let objects: [Any?] = [[:] as [String: Any], ["a": NSNull()], ["a": 1]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
