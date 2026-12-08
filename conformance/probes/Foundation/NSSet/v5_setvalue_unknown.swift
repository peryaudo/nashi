// SPDX-License-Identifier: Apache-2.0
// V5: setValue(_:forKey:) on a set of one NSString, alone in its probe: that it returns, or the call ends the process.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_v5_setvalue_unknown(_ r: Recorder) {
    let s = NSSet(array: [str("a")])
    r.record("before", true)
    s.setValue(7, forKey: "zzz")
    r.record("returned", true)
}
