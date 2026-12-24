// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_TimelineView_periodic_entries_exact_dates(_ r: Recorder) {
    let start = Date(timeIntervalSinceReferenceDate: 700_000_000.3)
    let interval = 0.1
    let entries = Array(PeriodicTimelineSchedule(from: start, by: interval).entries(from: start, mode: .normal).prefix(1001))
    var multiplied: [Bool] = []
    var summed: [Bool] = []
    var sum = start
    for index in 0...1000 {
        if [1, 3, 7, 10, 100, 1000].contains(index), index < entries.count {
            multiplied.append(entries[index] == start.addingTimeInterval(Double(index) * interval))
            summed.append(entries[index] == sum)
        }
        sum = sum.addingTimeInterval(interval)
    }
    r.record("count", entries.count)
    r.record("equals multiple", multiplied)
    r.record("equals running sum", summed)
}
