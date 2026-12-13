// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_offset_init(_ r: Recorder) {
    let a = Date(timeIntervalSinceReferenceDate: 748000000)
    for seconds in [-29, -30, -61, -3599, -20700, -64770, -90000] {
        let zone = TimeZone(secondsFromGMT: seconds)
        r.record("\(seconds).identifier", zone?.identifier)
        r.record("\(seconds).offset", zone?.secondsFromGMT(for: a))
        r.record("\(seconds).abbreviation", zone?.abbreviation(for: a))
    }
}
