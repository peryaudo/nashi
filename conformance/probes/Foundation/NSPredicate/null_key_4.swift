// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_null_key_4(_ r: Recorder) {
    let predicate = NSPredicate(format: "a BEGINSWITH 'x'")
    let objects: [Any?] = [[:] as [String: Any], ["a": NSNull()], ["a": "x"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
