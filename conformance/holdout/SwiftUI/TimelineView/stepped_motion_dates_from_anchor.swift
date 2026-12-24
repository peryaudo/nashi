// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_TimelineView_stepped_motion_dates_from_anchor(_ r: Recorder) {
    let anchor = Date(timeIntervalSinceReferenceDate: 500_000_000.75)
    for (key, interval) in [("quarter", 0.25), ("three", 3.0), ("tiny", 0.004)] {
        let entries = AnimationTimelineSchedule(minimumInterval: interval).entries(from: anchor, mode: .normal)
        r.record(key, entries.prefix(5).map { ($0.timeIntervalSince(anchor) * 1_000_000).rounded() / 1_000_000 })
    }
}
