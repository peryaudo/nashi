// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_description_nonzero_gmt_offset_timeZone(_ r: Recorder) {
    let zones: [(String, TimeZone)] = [
        ("plus3600", TimeZone(secondsFromGMT: 3600)!),
        ("minus7200", TimeZone(secondsFromGMT: -7200)!),
        ("gmtPlus8", TimeZone(identifier: "GMT+8")!),
        ("gmtMinus0330", TimeZone(identifier: "GMT-0330")!)
    ]
    for (k, tz) in zones {
        r.record("\(k)_identifier", tz.identifier)
        r.record("\(k)_description", tz.description)
        r.record("\(k)_offset", tz.secondsFromGMT(for: Date(timeIntervalSinceReferenceDate: 771681600)))
    }
}
