// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_collection_nsmutableset(_ r: Recorder) {
    let source = NSMutableSet(array: [8, 3, 6, 1])
    var seen: [Int] = []
    let predicate = NSPredicate { object, _ in
        guard let value = object as? Int else { return false }
        seen.append(value)
        return value > 4
    }
    source.filter(using: predicate)
    r.record("seen", seen.count)
    r.record("remaining", source.allObjects.compactMap { $0 as? Int }.sorted())
}
