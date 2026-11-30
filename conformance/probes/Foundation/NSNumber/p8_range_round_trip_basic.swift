// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_p8_range_round_trip_basic(_ r: Recorder) {
    let v = NSValue(range: NSRange(location: 4, length: 10))
    let back = v.rangeValue
    r.record("location", String(back.location))
    r.record("length", String(back.length))
}
