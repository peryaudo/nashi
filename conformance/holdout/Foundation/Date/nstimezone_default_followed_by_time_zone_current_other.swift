// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_nstimezone_default_followed_by_time_zone_current_other(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    guard let first = TimeZone(identifier: "America/Sao_Paulo"), let second = TimeZone(identifier: "Australia/Adelaide") else {
        r.record("zone", "missing")
        return
    }
    NSTimeZone.default = first
    let followsFirst = TimeZone.current.identifier == "America/Sao_Paulo"
    NSTimeZone.default = second
    let followsSecond = TimeZone.current.identifier == "Australia/Adelaide"
    r.record("currentFollowsDefault", followsFirst && followsSecond)
}
