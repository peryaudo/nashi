// SPDX-License-Identifier: Apache-2.0
// G8: the encodings of the scalar answers.
import Foundation
import ProbeKit

private final class Sc: NSObject {
    @objc var i: Int = 7
    @objc var d: Double = 1.5
    @objc var b: Bool = true
    @objc var s: String = "x"
    @objc var o: String? = nil
}

func probe_Foundation_KVC_g7_objc_types(_ r: Recorder) {
    let o = Sc()
    r.record("int", String(cString: (o.value(forKey: "i") as! NSNumber).objCType))
    r.record("double", String(cString: (o.value(forKey: "d") as! NSNumber).objCType))
    r.record("bool", String(cString: (o.value(forKey: "b") as! NSNumber).objCType))
}
