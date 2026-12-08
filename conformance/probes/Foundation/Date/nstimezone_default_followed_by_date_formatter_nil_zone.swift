// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_nstimezone_default_followed_by_date_formatter_nil_zone(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let tokyo = TimeZone(identifier: "Asia/Tokyo"), let chatham = TimeZone(identifier: "Pacific/Chatham"),
          let other = TimeZone(identifier: "Europe/Lisbon") else {
        r.record("zone", "missing")
        return
    }
    let formatter = DateFormatter()
    NSTimeZone.default = tokyo
    formatter.timeZone = other
    formatter.timeZone = nil
    let first = formatter.timeZone.identifier == "Asia/Tokyo"
    NSTimeZone.default = chatham
    formatter.timeZone = other
    formatter.timeZone = nil
    let second = formatter.timeZone.identifier == "Pacific/Chatham"
    r.record("nilZoneIsDefault", first && second)
}
