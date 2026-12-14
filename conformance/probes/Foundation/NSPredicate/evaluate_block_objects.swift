// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_block_objects(_ r: Recorder) {
    let predicate = NSPredicate { object, _ in
        guard let value = object as? String else { return false }
        return value.count == 2
    }
    let objects: [Any?] = [nil, "a", "ab", "abc", 12]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
