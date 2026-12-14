// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_filter_all_none_nsmutableorderedset(_ r: Recorder) {
    for keep in [true, false] {
        let source = NSMutableOrderedSet(array: [3, 1, 2])
        let predicate = NSPredicate(value: keep)
        source.filter(using: predicate)
        r.record(String(keep), source.array.compactMap { $0 as? Int })
    }
}
