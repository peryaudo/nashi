// SPDX-License-Identifier: Apache-2.0
// T1: a String property takes an NSString, then the empty string.
import Foundation
import ProbeKit

private final class Sc: NSObject {
    @objc var i: Int = 7
    @objc var d: Double = 1.5
    @objc var b: Bool = true
    @objc var s: String = "x"
    @objc var o: String? = nil
}

func probe_Foundation_KVC_s7_set_string_other(_ r: Recorder) {
    let o = Sc()
    o.setValue("a" as NSString, forKey: "s")
    r.record("nsstring", o.s)
    o.setValue("", forKey: "s")
    r.record("empty", o.s)
}
