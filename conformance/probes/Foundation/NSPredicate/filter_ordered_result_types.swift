// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_filter_ordered_result_types(_ r: Recorder) {
    let source = NSOrderedSet(array: [1, 2])
    let mutable = NSMutableOrderedSet(array: [1, 2])
    let predicate = NSPredicate(value: true)
    r.record("fromImmutable", source.filtered(using: predicate) is NSMutableOrderedSet)
    r.record("fromMutable", mutable.filtered(using: predicate) is NSMutableOrderedSet)
}
