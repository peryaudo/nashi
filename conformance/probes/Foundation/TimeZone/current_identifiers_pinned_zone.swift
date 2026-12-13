// SPDX-License-Identifier: Apache-2.0
// U17: under the pinned zone.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_current_identifiers_pinned_zone(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    let zones: [(String, TimeZone)] = [
        ("current", .current),
        ("autoupdating", .autoupdatingCurrent),
        ("system", NSTimeZone.system),
        ("local", NSTimeZone.local),
        ("default", NSTimeZone.default),
    ]
    for (label, zone) in zones {
        r.record("\(label).identifier", zone.identifier)
        r.record("\(label).offset", zone.secondsFromGMT(for: j))
    }
}
