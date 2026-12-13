// SPDX-License-Identifier: Apache-2.0
// G13: the empty key; the call is last and may end the process.
import Foundation
import ProbeKit

private final class Sc: NSObject {
    @objc var i: Int = 7
    @objc var d: Double = 1.5
    @objc var b: Bool = true
    @objc var s: String = "x"
    @objc var o: String? = nil
}

func probe_Foundation_KVC_g13_empty_key(_ r: Recorder) {
    let o = Sc()
    r.record("before", o.i)
    r.record("by_empty_key", o.value(forKey: "") == nil)
}
