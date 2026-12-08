// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_nstimezone_default_followed_by_date_formatter(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let tokyo = TimeZone(identifier: "Asia/Tokyo"), let chatham = TimeZone(identifier: "Pacific/Chatham") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = tokyo
    let firstFormatter = DateFormatter()
    let first = firstFormatter.timeZone.identifier == "Asia/Tokyo"
    NSTimeZone.default = chatham
    let secondFormatter = DateFormatter()
    let second = secondFormatter.timeZone.identifier == "Pacific/Chatham"
    r.record("formatterFollowsDefault", first && second)
}
