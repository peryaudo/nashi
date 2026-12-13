// SPDX-License-Identifier: Apache-2.0
// D4: setValuesForKeys(_:) stores a number into an Int property.
import Foundation
import ProbeKit

private final class Bt: NSObject {
    @objc var i: Int = 3
}

func probe_Foundation_KVC_d4_set_values_int(_ r: Recorder) {
    let o = Bt()
    o.setValuesForKeys(["i": -4])
    r.record("i", o.i)
}
