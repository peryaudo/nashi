// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_gmt_text_form(_ r: Recorder) {
    let a = Date(timeIntervalSinceReferenceDate: 748000000)
    for input in ["GMT-7", "UTC+09:45", "GMT-1800", "GMT-1830", "GMT+5.45", "UTC+99"] {
        let zone = TimeZone(identifier: input)
        r.record("\(input).identifier", zone?.identifier)
        r.record("\(input).offset", zone?.secondsFromGMT(for: a))
    }
}
