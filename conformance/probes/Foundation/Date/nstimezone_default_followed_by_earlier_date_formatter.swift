// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_nstimezone_default_followed_by_earlier_date_formatter(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let tokyo = TimeZone(identifier: "Asia/Tokyo"), let chatham = TimeZone(identifier: "Pacific/Chatham") else {
        r.record("zone", "missing")
        return
    }
    let formatter = DateFormatter()
    NSTimeZone.default = tokyo
    let first = formatter.timeZone.identifier == "Asia/Tokyo"
    NSTimeZone.default = chatham
    let second = formatter.timeZone.identifier == "Pacific/Chatham"
    r.record("earlierFormatterFollowsDefault", first && second)
}
