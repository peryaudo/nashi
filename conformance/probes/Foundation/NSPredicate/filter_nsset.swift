// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_filter_nsset(_ r: Recorder) {
    let source = NSSet(array: [5, 2, 3, 4, 1])
    var seen: [Int] = []
    let predicate = NSPredicate { object, _ in
        guard let value = object as? Int else { return false }
        seen.append(value)
        return value.isMultiple(of: 2)
    }
    let result = source.filtered(using: predicate)
    r.record("seen", seen.count)
    r.record("remaining", result.map { $0.base }.compactMap { $0 as? Int }.sorted())
}
