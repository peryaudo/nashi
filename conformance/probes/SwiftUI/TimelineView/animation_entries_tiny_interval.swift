// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_TimelineView_animation_entries_tiny_interval(_ r: Recorder) {
    let start = Date(timeIntervalSinceReferenceDate: 600_000_000)
    for (key, interval) in [("zero", 0.0), ("millisecond", 0.001)] {
        let entries = AnimationTimelineSchedule(minimumInterval: interval).entries(from: start, mode: .normal)
        r.record(key, entries.prefix(4).map { ($0.timeIntervalSince(start) * 1_000_000).rounded() / 1_000_000 })
    }
}
