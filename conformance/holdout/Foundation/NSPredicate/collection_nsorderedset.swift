// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_collection_nsorderedset(_ r: Recorder) {
    let source = NSOrderedSet(array: [8, 3, 6, 1])
    var seen: [Int] = []
    let predicate = NSPredicate { object, _ in
        guard let value = object as? Int else { return false }
        seen.append(value)
        return value > 4
    }
    let result = source.filtered(using: predicate)
    r.record("seen", seen)
    r.record("remaining", result.array.compactMap { $0 as? Int })
}
