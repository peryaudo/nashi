// SPDX-License-Identifier: Apache-2.0
// V5: the set of one NSString that setValue(_:forKey: zzz) ended the process on, one step short of the call.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_v5_setvalue_unknown_short(_ r: Recorder) {
    let s = NSSet(array: [str("a")])
    r.record("count", s.count)
    r.record("member", s.anyObject() as? String)
}
