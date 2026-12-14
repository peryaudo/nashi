// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_sort_mutable_ordered_set_membership(_ r: Recorder) {
    let members = [NSNumber(value: 3), NSNumber(value: 1), NSNumber(value: 2)]
    let values = NSMutableOrderedSet(array: members)
    values.sort(using: [NSSortDescriptor(key: "self", ascending: true)])
    r.record("count", values.count)
    r.record("retained", members.map { values.contains($0) })
}
