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
func probe_SwiftUI_TimelineView_anchored_grid_lookup_between_marks(_ r: Recorder) {
    let anchor = Date(timeIntervalSinceReferenceDate: 500_000_000)
    let schedule = PeriodicTimelineSchedule(from: anchor, by: 7)
    r.record("ahead", offsets(schedule.entries(from: anchor.addingTimeInterval(52), mode: .normal), anchor))
    r.record("behind", offsets(schedule.entries(from: anchor.addingTimeInterval(-52), mode: .normal), anchor))
}
