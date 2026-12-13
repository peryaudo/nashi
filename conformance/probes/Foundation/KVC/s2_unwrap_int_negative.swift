// SPDX-License-Identifier: Apache-2.0
// T4: negative fractional values unwrapped into an Int property.
import Foundation
import ProbeKit

private final class Sc: NSObject {
    @objc var i: Int = 7
}

func probe_Foundation_KVC_s2_unwrap_int_negative(_ r: Recorder) {
    let o = Sc()
    o.setValue(NSNumber(value: -2.5), forKey: "i")
    r.record("from_negative_half", o.i)
    o.setValue(NSNumber(value: -3.9), forKey: "i")
    r.record("from_negative_near_four", o.i)
}
