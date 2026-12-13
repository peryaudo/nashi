// SPDX-License-Identifier: Apache-2.0
// U28.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_copy_offset(_ r: Recorder) {
    let zone = NSTimeZone(forSecondsFromGMT: -3600)
    let copy = zone.copy(with: nil) as! NSTimeZone
    r.record("name", copy.name)
    r.record("offset", copy.secondsFromGMT(for: Date(timeIntervalSinceReferenceDate: 0)))
    r.record("identical", copy === zone)
}
