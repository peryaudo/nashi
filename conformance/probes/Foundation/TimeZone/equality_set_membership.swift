// SPDX-License-Identifier: Apache-2.0
// U21: hashing in a set.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_equality_set_membership(_ r: Recorder) {
    let zones = [
        TimeZone(identifier: "Asia/Tokyo")!, TimeZone(identifier: "Asia/Tokyo")!,
        TimeZone(identifier: "Asia/Seoul")!, TimeZone(secondsFromGMT: 32400)!,
    ]
    r.record("distinct", Set(zones).count)
    r.record("tokyoNotSeoul", zones[0] != zones[2])
}
