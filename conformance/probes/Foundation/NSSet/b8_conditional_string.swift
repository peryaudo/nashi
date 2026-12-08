// SPDX-License-Identifier: Apache-2.0
// B8: that NSSet cast as? Set<String>: is nil and count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_b8_conditional_string(_ r: Recorder) {
    let s = NSSet(array: [str("\u{e9}"), str("e\u{301}")])
    let x = s as? Set<String>
    r.record("is_nil", x == nil)
    r.record("count", x?.count)
}
