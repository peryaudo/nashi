// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_TimelineView_every_minute_entries_rounding(_ r: Recorder) {
    let inputs: [Double] = [600_000_000, 600_000_059.999, 600_000_000.25, -90.5, -120]
    for (index, input) in inputs.enumerated() {
        let entries = EveryMinuteTimelineSchedule().entries(from: Date(timeIntervalSinceReferenceDate: input), mode: .normal)
        r.record("case \(index)", entries.prefix(3).map { $0.timeIntervalSinceReferenceDate })
    }
}
