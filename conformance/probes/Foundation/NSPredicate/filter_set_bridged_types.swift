// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_filter_set_bridged_types(_ r: Recorder) {
    let set = NSSet(array: [NSNumber(value: 3), NSNumber(value: 7)])
    let result = set.filtered(using: NSPredicate(value: true))
    r.record("numbers", result.compactMap { ($0.base as? NSNumber)?.intValue }.sorted())
    r.record("integers", result.compactMap { $0.base as? Int }.sorted())
}
