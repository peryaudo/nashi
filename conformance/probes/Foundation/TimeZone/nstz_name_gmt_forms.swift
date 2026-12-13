// SPDX-License-Identifier: Apache-2.0
// U5: GMT forms through the class initializer.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_name_gmt_forms(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    for input in ["GMT+8", "GMT+08:30", "UTC", "GMT", "GMT+19"] {
        let zone = NSTimeZone(name: input)
        let key = input.isEmpty ? "empty" : input
        r.record("\(key).name", zone?.name)
        r.record("\(key).offset", zone?.secondsFromGMT(for: j))
    }
}
