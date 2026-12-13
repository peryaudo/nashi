// SPDX-License-Identifier: Apache-2.0
// U5: whether init(name:data:) ignores three bytes of data.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_name_data_ignored(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    let plain = NSTimeZone(name: "Asia/Tokyo")!
    let zone = NSTimeZone(name: "Asia/Tokyo", data: Data([1, 2, 3]))
    r.record("name", zone?.name)
    r.record("offset", zone?.secondsFromGMT(for: j))
    r.record("isEqualToPlain", zone?.isEqual(to: plain as TimeZone))
    r.record("equalsPlain", zone.map { $0 == plain })
}
