// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_filter_nsmutableset(_ r: Recorder) {
    let source = NSMutableSet(array: [5, 2, 3, 4, 1])
    var seen: [Int] = []
    let predicate = NSPredicate { object, _ in
        guard let value = object as? Int else { return false }
        seen.append(value)
        return value.isMultiple(of: 2)
    }
    source.filter(using: predicate)
    r.record("seen", seen.count)
    r.record("remaining", source.allObjects.compactMap { $0 as? Int }.sorted())
}
