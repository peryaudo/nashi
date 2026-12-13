// SPDX-License-Identifier: Apache-2.0
// S8: a CGSize setter given an NSValue of an NSRange, whose encoding differs and whose size is equal.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var v: CGSize = CGSize(width: 11, height: 13)
}

func probe_Foundation_KVC_s8_range_value_to_size(_ r: Recorder) {
    let o = Holder()
    // The components are the bit patterns of two doubles, so a byte copy and a
    // numeric conversion give different sizes.
    let range = NSRange(
        location: Int(Double(1.5).bitPattern),
        length: Int(Double(2.5).bitPattern))
    o.setValue(NSValue(range: range), forKey: "v")
    r.record("width", Double(o.v.width))
    r.record("height", Double(o.v.height))
}
