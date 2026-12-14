// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_filter_empty_nsset(_ r: Recorder) {
    let source = NSSet()
    var calls = 0
    let predicate = NSPredicate { _, _ in
        calls += 1
        return true
    }
    let result = source.filtered(using: predicate)
    r.record("calls", calls)
    r.record("count", result.count)
}
