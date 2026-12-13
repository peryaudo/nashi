// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_equality_time_zone_other_zones(_ r: Recorder) {
    let a = DateComponents(timeZone: TimeZone(identifier: "Asia/Tokyo")!, year: 1)
    r.record("sameZone", a == DateComponents(timeZone: TimeZone(identifier: "Asia/Tokyo")!, year: 1))
    r.record("otherZone", a == DateComponents(timeZone: TimeZone(identifier: "Asia/Seoul")!, year: 1))
}
