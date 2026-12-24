// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Custom: TimelineSchedule {
    func entries(from startDate: Date, mode: Mode) -> [Date] { [startDate] }
}
private func requireMode<T: Equatable & Hashable & Sendable & SendableMetatype>(_: T.Type) {}

@MainActor
func probe_SwiftUI_TimelineView_compile_protocol_and_mode(_ r: Recorder) {
    let reference = { (date: Date) in
        let _: [TimelineScheduleMode] = [.normal, .lowFrequency]
        let _: Custom.Mode = TimelineScheduleMode.normal
        let _: Custom.Entries = Custom().entries(from: date, mode: .normal)
        requireMode(TimelineScheduleMode.self)
    }
    _ = reference
    r.record("compiles", true)
}
