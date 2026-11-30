// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_x2_sort_by_compare(_ r: Recorder) {
    let numbers = [NSNumber(value: Double(2.5)), NSNumber(value: Int(1)), NSNumber(value: true), NSNumber(value: UInt64(3)), NSNumber(value: Float(-1.5)), NSNumber(value: Int(0))]
    let sorted = numbers.sorted { $0.compare($1) == .orderedAscending }
    r.record("order", sorted.map { $0.stringValue })
}
