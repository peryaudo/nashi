// SPDX-License-Identifier: Apache-2.0
// G4: a non-@objc stored property _hidden asked as hidden; the call is last and may end the process.
import Foundation
import ProbeKit

private final class Hid: NSObject {
    var _hidden = 5
}

func probe_Foundation_KVC_g11_ivar_hidden(_ r: Recorder) {
    let o = Hid()
    r.record("own_value", o._hidden)
    r.record("by_key", o.value(forKey: "hidden") as? Int)
}
