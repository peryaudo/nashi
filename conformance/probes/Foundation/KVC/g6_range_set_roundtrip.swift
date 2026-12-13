// SPDX-License-Identifier: Apache-2.0
// G6: setValue(NSValue(range:), forKey:) stores an NSRange that reads back unchanged.
import Foundation
import ProbeKit

private final class RangeHolder2: NSObject {
    @objc var r: NSRange = NSRange(location: 0, length: 0)
}

func probe_Foundation_KVC_g6_range_set_roundtrip(_ r: Recorder) {
    let o = RangeHolder2()
    o.setValue(NSValue(range: NSRange(location: 7, length: 0)), forKey: "r")
    r.record("location", o.r.location)
    r.record("length", o.r.length)
    let back = o.value(forKey: "r") as? NSValue
    r.record("back_location", back?.rangeValue.location ?? -1)
    r.record("back_length", back?.rangeValue.length ?? -1)
}
