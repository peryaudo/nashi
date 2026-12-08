// SPDX-License-Identifier: Apache-2.0
// B8: that NSSet cast as! Set<NSString>: count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_b8_forced_nsstring(_ r: Recorder) {
    let s = NSSet(array: [str("\u{e9}"), str("e\u{301}")])
    let x = s as! Set<NSString>
    r.record("count", x.count)
}
