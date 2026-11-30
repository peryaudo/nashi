// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_x2_sort_by_compare_other(_ r: Recorder) {
    let numbers = [NSNumber(value: Int8(-3)), NSNumber(value: Double(0.5)), NSNumber(value: UInt16(7)), NSNumber(value: false), NSNumber(value: Float(2.25))]
    let sorted = numbers.sorted { $0.compare($1) == .orderedAscending }
    r.record("order", sorted.map { $0.stringValue })
}
