// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func rounded(_ value: Double) -> Double {
    (value * 1000).rounded() / 1000
}

private func offsets<S: Sequence>(_ entries: S, _ base: Date, _ count: Int = 4) -> [Double] where S.Element == Date {
    entries.prefix(count).map { rounded($0.timeIntervalSince(base)) }
}

@MainActor
func probe_SwiftUI_TimelineView_periodic_entries_before_start(_ r: Recorder) {
    let start = Date(timeIntervalSinceReferenceDate: 600_000_000)
    let schedule = PeriodicTimelineSchedule(from: start, by: 10)
    r.record("before", offsets(schedule.entries(from: start.addingTimeInterval(-37), mode: .normal), start))
    r.record("earlier boundary", offsets(schedule.entries(from: start.addingTimeInterval(-30), mode: .normal), start))
    r.record("later boundary", offsets(schedule.entries(from: start.addingTimeInterval(30), mode: .normal), start))
}
