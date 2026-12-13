// SPDX-License-Identifier: Apache-2.0
// U8: a zone made from an offset.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_next_transition_offset_zone(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    let zone = TimeZone(secondsFromGMT: 3600)!
    r.record("next", zone.nextDaylightSavingTimeTransition(after: j)?.timeIntervalSinceReferenceDate)
}
