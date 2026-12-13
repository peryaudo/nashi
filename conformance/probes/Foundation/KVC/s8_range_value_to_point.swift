// SPDX-License-Identifier: Apache-2.0
// S8: a CGPoint setter given an NSValue of an NSRange, whose encoding differs and whose size is equal.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var v: CGPoint = CGPoint(x: 7, y: 9)
}

func probe_Foundation_KVC_s8_range_value_to_point(_ r: Recorder) {
    let o = Holder()
    // The components are the bit patterns of 1.5 and 2.5, so a byte copy and a
    // numeric conversion give different points.
    let range = NSRange(
        location: Int(Double(1.5).bitPattern),
        length: Int(Double(2.5).bitPattern))
    o.setValue(NSValue(range: range), forKey: "v")
    r.record("x", Double(o.v.x))
    r.record("y", Double(o.v.y))
}
