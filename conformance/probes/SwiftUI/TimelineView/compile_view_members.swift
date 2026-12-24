// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func requireView<T: View>(_: T.Type) {}
private func requireCadence<T: Comparable & Hashable & Sendable & SendableMetatype>(_: T.Type) {}

@MainActor
func probe_SwiftUI_TimelineView_compile_view_members(_ r: Recorder) {
    let reference = { (context: TimelineViewDefaultContext) in
        let _: Date = context.date
        let _: TimelineView<EveryMinuteTimelineSchedule, Never>.Context.Cadence = context.cadence
        let _: TimelineView<EveryMinuteTimelineSchedule, Never>.Context = context
        let _: TimelineView<PeriodicTimelineSchedule, Color> =
            TimelineView(.periodic(from: Date(), by: 1)) { (_: TimelineViewDefaultContext) in Color.red }
        let _: TimelineView<EveryMinuteTimelineSchedule, Color> =
            TimelineView(.everyMinute) { (_: TimelineView<EveryMinuteTimelineSchedule, Color>.Context) in Color.red }
        let _: Never.Type = TimelineView<EveryMinuteTimelineSchedule, Color>.Body.self
        requireView(TimelineView<EveryMinuteTimelineSchedule, Color>.self)
        typealias Cadence = TimelineViewDefaultContext.Cadence
        let _: [Cadence] = [.live, .seconds, .minutes]
        let _: Bool = Cadence.live < Cadence.minutes
        requireCadence(Cadence.self)
    }
    _ = reference
    r.record("compiles", true)
}
