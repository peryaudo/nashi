// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_equality_time_zone_gmt_vs_utc(_ r: Recorder) {
    let g = DateComponents(timeZone: TimeZone(identifier: "GMT")!, year: 1)
    let u = DateComponents(timeZone: TimeZone(identifier: "UTC")!, year: 1)
    let z = DateComponents(timeZone: TimeZone(secondsFromGMT: 0)!, year: 1)
    r.record("gmtVsUtc", g == u)
    r.record("gmtVsOffset", g == z)
    r.record("gmtVsGmt", g == DateComponents(timeZone: TimeZone(identifier: "GMT")!, year: 1))
    r.record("withVsWithoutZone", g == DateComponents(year: 1))
}
