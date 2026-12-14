// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_filter_all_none_nsset(_ r: Recorder) {
    for keep in [true, false] {
        let source = NSSet(array: [3, 1, 2])
        let predicate = NSPredicate(value: keep)
        let result = source.filtered(using: predicate)
        r.record(String(keep), result.map { $0.base }.compactMap { $0 as? Int }.sorted())
    }
}
