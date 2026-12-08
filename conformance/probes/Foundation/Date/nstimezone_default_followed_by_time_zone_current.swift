// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_nstimezone_default_followed_by_time_zone_current(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let tokyo = TimeZone(identifier: "Asia/Tokyo"), let chatham = TimeZone(identifier: "Pacific/Chatham") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = tokyo
    let first = TimeZone.current.identifier == "Asia/Tokyo"
    NSTimeZone.default = chatham
    let second = TimeZone.current.identifier == "Pacific/Chatham"
    r.record("currentFollowsDefault", first && second)
}
