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
func probe_SwiftUI_TimelineView_listed_moments_returned_verbatim(_ r: Recorder) {
    let base = Date(timeIntervalSinceReferenceDate: 500_000_000)
    let dates = [3.0, 1, 2, 2, -8].map { base.addingTimeInterval($0) }
    let schedule = ExplicitTimelineSchedule(dates)
    r.record("early", offsets(schedule.entries(from: base.addingTimeInterval(-100), mode: .normal), base, 10))
    r.record("late", offsets(schedule.entries(from: base.addingTimeInterval(2), mode: .normal), base, 10))
}
