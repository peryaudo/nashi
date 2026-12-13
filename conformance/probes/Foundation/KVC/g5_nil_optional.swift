// SPDX-License-Identifier: Apache-2.0
// G8: value(forKey:) of an optional String property that is nil.
import Foundation
import ProbeKit

private final class Sc: NSObject {
    @objc var i: Int = 7
    @objc var d: Double = 1.5
    @objc var b: Bool = true
    @objc var s: String = "x"
    @objc var o: String? = nil
}

func probe_Foundation_KVC_g5_nil_optional(_ r: Recorder) {
    let o = Sc()
    let v = o.value(forKey: "o")
    r.record("is_nil", v == nil)
    r.record("is_null", v is NSNull)
    o.o = "set"
    r.record("after_set", o.value(forKey: "o") as? String)
}
