// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c14_set_count_mixed_kinds_other(_ r: Recorder) {
    var set = Set<NSNumber>()
    set.insert(NSNumber(value: Int(2)))
    set.insert(NSNumber(value: Double(2.0)))
    set.insert(NSNumber(value: Int8(2)))
    set.insert(NSNumber(value: Double(2.5)))
    r.record("count", set.count)
}
