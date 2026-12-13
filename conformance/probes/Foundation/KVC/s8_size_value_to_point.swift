// SPDX-License-Identifier: Apache-2.0
// S8: a CGPoint setter given an NSValue with the CGSize encoding, whose size is equal.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var v: CGPoint = CGPoint(x: 7, y: 9)
    @objc var size: CGSize = CGSize(width: 11, height: 13)
}

func probe_Foundation_KVC_s8_size_value_to_point(_ r: Recorder) {
    let o = Holder()
    guard let point = o.value(forKey: "v") as? NSValue,
          let size = o.value(forKey: "size") as? NSValue else {
        r.record("is_value", false)
        return
    }
    r.record("same_encoding", String(cString: point.objCType) == String(cString: size.objCType))
    var new = CGSize(width: 1.5, height: -2)
    let boxed = NSValue(bytes: &new, objCType: size.objCType)
    o.setValue(boxed, forKey: "v")
    r.record("x", Double(o.v.x))
    r.record("y", Double(o.v.y))
}
