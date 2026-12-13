// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_class_name_init(_ r: Recorder) {
    let a = Date(timeIntervalSinceReferenceDate: 748000000)
    for input in ["Europe/Paris", "Asia/Rangoon", "GMT-07:00", "Europe/Atlantis"] {
        let zone = NSTimeZone(name: input)
        r.record("\(input).name", zone?.name)
        r.record("\(input).offset", zone?.secondsFromGMT(for: a))
        r.record("\(input).withData", NSTimeZone(name: input, data: Data([9]))?.name)
    }
}
