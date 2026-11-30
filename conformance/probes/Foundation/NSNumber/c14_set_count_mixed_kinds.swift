// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c14_set_count_mixed_kinds(_ r: Recorder) {
    var set = Set<NSNumber>()
    set.insert(NSNumber(value: Int(1)))
    set.insert(NSNumber(value: Double(1.0)))
    set.insert(NSNumber(value: true))
    set.insert(NSNumber(value: Int(2)))
    r.record("count", set.count)
}
