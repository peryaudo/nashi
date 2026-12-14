// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_filter_all_none_nsmutableset(_ r: Recorder) {
    for keep in [true, false] {
        let source = NSMutableSet(array: [3, 1, 2])
        let predicate = NSPredicate(value: keep)
        source.filter(using: predicate)
        r.record(String(keep), source.allObjects.compactMap { $0 as? Int }.sorted())
    }
}
