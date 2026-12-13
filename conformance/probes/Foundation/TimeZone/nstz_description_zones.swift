// SPDX-License-Identifier: Apache-2.0
// U24: zones without daylight saving.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_description_zones(_ r: Recorder) {
    let zones: [(String, NSTimeZone)] = [
        ("tokyo", NSTimeZone(name: "Asia/Tokyo")!),
        ("hour", NSTimeZone(forSecondsFromGMT: 3600)),
        ("gmt", NSTimeZone(name: "GMT")!),
    ]
    for (label, zone) in zones {
        r.record("\(label).description", zone.description)
        r.record("\(label).debugDescription", zone.debugDescription)
    }
}
