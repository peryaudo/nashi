// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_TimelineView_minute_rollover_lookup_values(_ r: Recorder) {
    let inputs: [Double] = [720_000_179.5, 720_000_180, -31_622_400.001]
    for (index, input) in inputs.enumerated() {
        let entries = EveryMinuteTimelineSchedule().entries(from: Date(timeIntervalSinceReferenceDate: input), mode: .normal)
        r.record("case \(index)", entries.prefix(4).map { $0.timeIntervalSinceReferenceDate })
    }
}
