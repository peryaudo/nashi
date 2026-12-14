// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compound_short_circuit_and(_ r: Recorder) {
    var calls = 0
    let block = NSPredicate { _, _ in
        calls += 1
        return true
    }
    let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [NSPredicate(value: false), block])
    r.record("matches", predicate.evaluate(with: nil))
    r.record("calls", calls)
}
