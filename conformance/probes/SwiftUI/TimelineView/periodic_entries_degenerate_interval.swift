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
func probe_SwiftUI_TimelineView_periodic_entries_degenerate_interval(_ r: Recorder) {
    let start = Date(timeIntervalSinceReferenceDate: 600_000_000)
    let date = start.addingTimeInterval(25)
    r.record("zero", offsets(PeriodicTimelineSchedule(from: start, by: 0).entries(from: date, mode: .normal), start, 3))
    r.record("negative", offsets(PeriodicTimelineSchedule(from: start, by: -10).entries(from: date, mode: .normal), start, 3))
}
