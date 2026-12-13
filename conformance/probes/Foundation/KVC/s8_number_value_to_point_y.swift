// SPDX-License-Identifier: Apache-2.0
// S8: the y a CGPoint setter receives from an NSNumber.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var v: CGPoint = CGPoint(x: 7, y: 9)
}

func probe_Foundation_KVC_s8_number_value_to_point_y(_ r: Recorder) {
    let o = Holder()
    o.setValue(NSNumber(value: -2.5), forKey: "v")
    // The initial y, the boxed double (-2.5) and zero tell the answers
    // apart. The oracle's repeated runs reject an unstable value.
    r.record("y", Double(o.v.y))
}
