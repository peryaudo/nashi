// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func requireSchedule<T: TimelineSchedule>(_: T.Type) {}
private func requireSendable<T: Sendable & SendableMetatype>(_: T.Type) {}

@MainActor
func probe_SwiftUI_TimelineView_compile_schedule_members(_ r: Recorder) {
    let reference = { (date: Date) in
        let _: AnimationTimelineSchedule = .animation
        let _: AnimationTimelineSchedule = .animation()
        let _: AnimationTimelineSchedule = .animation(minimumInterval: 0.5, paused: true)
        let _: AnimationTimelineSchedule = AnimationTimelineSchedule()
        let _: AnimationTimelineSchedule = AnimationTimelineSchedule(minimumInterval: nil, paused: false)
        let _: EveryMinuteTimelineSchedule = .everyMinute
        let _: EveryMinuteTimelineSchedule = EveryMinuteTimelineSchedule()
        let _: PeriodicTimelineSchedule = .periodic(from: date, by: 1)
        let _: PeriodicTimelineSchedule = PeriodicTimelineSchedule(from: date, by: 1)
        let _: ExplicitTimelineSchedule<[Date]> = .explicit([date])
        let _: ExplicitTimelineSchedule<[Date]> = ExplicitTimelineSchedule([date])
        requireSchedule(AnimationTimelineSchedule.self)
        requireSchedule(EveryMinuteTimelineSchedule.self)
        requireSchedule(PeriodicTimelineSchedule.self)
        let _: any TimelineSchedule = ExplicitTimelineSchedule([date])
        requireSendable(AnimationTimelineSchedule.self)
        requireSendable(EveryMinuteTimelineSchedule.self)
        requireSendable(PeriodicTimelineSchedule.self)
    }
    _ = reference
    r.record("compiles", true)
}
