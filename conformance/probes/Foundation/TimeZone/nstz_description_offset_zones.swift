// SPDX-License-Identifier: Apache-2.0
// U24: zones without daylight saving.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_description_offset_zones(_ r: Recorder) {
    let zones: [(String, NSTimeZone)] = [
        ("west", NSTimeZone(forSecondsFromGMT: -12600)),
        ("zero", NSTimeZone(forSecondsFromGMT: 0)),
        ("kolkata", NSTimeZone(name: "Asia/Kolkata")!),
    ]
    for (label, zone) in zones {
        r.record("\(label).description", zone.description)
        r.record("\(label).debugDescription", zone.debugDescription)
    }
}
