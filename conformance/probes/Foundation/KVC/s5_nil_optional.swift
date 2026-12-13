// SPDX-License-Identifier: Apache-2.0
// T5: a nil for an optional String property clears it.
import Foundation
import ProbeKit

private final class Sc: NSObject {
    @objc var i: Int = 7
    @objc var d: Double = 1.5
    @objc var b: Bool = true
    @objc var s: String = "x"
    @objc var o: String? = nil
}

func probe_Foundation_KVC_s5_nil_optional(_ r: Recorder) {
    let o = Sc()
    o.o = "x"
    o.setValue(nil, forKey: "o")
    r.record("is_nil", o.o == nil)
}
