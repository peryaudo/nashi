// SPDX-License-Identifier: Apache-2.0
// U28.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_copy_named(_ r: Recorder) {
    let zone = NSTimeZone(name: "Asia/Tokyo")!
    let copy = zone.copy() as! NSTimeZone
    r.record("name", copy.name)
    r.record("equal", copy.isEqual(to: zone as TimeZone))
    r.record("identical", copy === zone)
}
