// SPDX-License-Identifier: Apache-2.0
// S8: a CGPoint setter given the NSString "{3, 4}".
import Foundation
import ProbeKit

private final class CGPointHolder: NSObject {
    @objc var v: CGPoint = CGPoint(x: 7, y: 9)
}

func probe_Foundation_KVC_s8_string_to_point(_ r: Recorder) {
    let o = CGPointHolder()
    o.setValue("{3, 4}" as NSString, forKey: "v")
    r.record("x", Double(o.v.x))
    r.record("y", Double(o.v.y))
}
