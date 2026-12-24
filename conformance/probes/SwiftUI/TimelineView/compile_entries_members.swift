// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func requireSequence<T: Sequence>(_: T.Type) where T.Element == Date {}
private func requireIterator<T: Sequence & IteratorProtocol & Sendable & SendableMetatype>(_: T.Type) {}

@MainActor
func probe_SwiftUI_TimelineView_compile_entries_members(_ r: Recorder) {
    let reference = { (date: Date, mode: TimelineScheduleMode) in
        let animation: AnimationTimelineSchedule.Entries = AnimationTimelineSchedule().entries(from: date, mode: mode)
        var animationIterator = animation.makeIterator()
        let _: Date? = animationIterator.next()
        requireSequence(AnimationTimelineSchedule.Entries.self)
        let minute: EveryMinuteTimelineSchedule.Entries = EveryMinuteTimelineSchedule().entries(from: date, mode: mode)
        var minuteIterator = minute
        let _: Date? = minuteIterator.next()
        requireIterator(EveryMinuteTimelineSchedule.Entries.self)
        let periodic: PeriodicTimelineSchedule.Entries = PeriodicTimelineSchedule(from: date, by: 1).entries(from: date, mode: mode)
        var periodicIterator = periodic
        let _: Date? = periodicIterator.next()
        requireIterator(PeriodicTimelineSchedule.Entries.self)
        let _: [Date] = ExplicitTimelineSchedule([date]).entries(from: date, mode: mode)
    }
    _ = reference
    r.record("compiles", true)
}
