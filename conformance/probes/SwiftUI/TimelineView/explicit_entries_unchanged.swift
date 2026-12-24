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
func probe_SwiftUI_TimelineView_explicit_entries_unchanged(_ r: Recorder) {
    let base = Date(timeIntervalSinceReferenceDate: 600_000_000)
    let dates = [30.0, -10, 20, 20, 5].map { base.addingTimeInterval($0) }
    let schedule = ExplicitTimelineSchedule(dates)
    r.record("normal", offsets(schedule.entries(from: base, mode: .normal), base, 10))
    r.record("late start", offsets(schedule.entries(from: base.addingTimeInterval(100), mode: .normal), base, 10))
}
