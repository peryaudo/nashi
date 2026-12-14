// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_kvc_struct(_ r: Recorder) {
    struct Value {
        let number: Int
    }
    let predicate = NSPredicate(format: "number == 7")
    r.record("before", true)
    r.record("matches", predicate.evaluate(with: Value(number: 7)))
}
