// SPDX-License-Identifier: Apache-2.0
// S8: a CGSize setter given an NSValue with the CGPoint encoding, whose size is equal.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var v: CGSize = CGSize(width: 11, height: 13)
    @objc var point: CGPoint = CGPoint(x: 7, y: 9)
}

func probe_Foundation_KVC_s8_point_value_to_size(_ r: Recorder) {
    let o = Holder()
    guard let size = o.value(forKey: "v") as? NSValue,
          let point = o.value(forKey: "point") as? NSValue else {
        r.record("is_value", false)
        return
    }
    r.record("same_encoding", String(cString: size.objCType) == String(cString: point.objCType))
    var new = CGPoint(x: 1.5, y: -2)
    let boxed = NSValue(bytes: &new, objCType: point.objCType)
    o.setValue(boxed, forKey: "v")
    r.record("width", Double(o.v.width))
    r.record("height", Double(o.v.height))
}
