// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_name_style(_ r: Recorder) {
    for raw in [Int.min, 2, 4, 100] {
        r.record("\(raw)", NSTimeZone.NameStyle(rawValue: raw).map { $0.rawValue })
    }
    r.record("distinct", Set<TimeZone.NameStyle>([.daylightSaving, .shortDaylightSaving, .daylightSaving]).count)
}
