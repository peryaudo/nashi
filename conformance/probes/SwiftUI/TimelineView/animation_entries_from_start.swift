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
func probe_SwiftUI_TimelineView_animation_entries_from_start(_ r: Recorder) {
    let start = Date(timeIntervalSinceReferenceDate: 600_000_000.4)
    r.record("no interval", AnimationTimelineSchedule().entries(from: start, mode: .normal).prefix(5)
        .map { ($0.timeIntervalSince(start) * 1_000_000).rounded() / 1_000_000 })
    r.record("half second", offsets(AnimationTimelineSchedule(minimumInterval: 0.5).entries(from: start, mode: .normal), start, 5))
}
