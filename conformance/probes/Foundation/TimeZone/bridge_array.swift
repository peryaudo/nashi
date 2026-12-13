// SPDX-License-Identifier: Apache-2.0
// U34: zones in a bridged array.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_bridge_array(_ r: Recorder) {
    let values = [TimeZone(identifier: "Asia/Tokyo")!, TimeZone(secondsFromGMT: 3600)!]
    let objects = values as NSArray
    r.record("names", objects.compactMap { ($0 as? NSTimeZone)?.name })
    r.record("back", (objects as? [TimeZone])?.map(\.identifier))
}
