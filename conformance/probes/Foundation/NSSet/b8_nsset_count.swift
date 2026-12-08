// SPDX-License-Identifier: Apache-2.0
// B8: an NSSet of the NSStrings U+00E9 and e U+0301: count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_b8_nsset_count(_ r: Recorder) {
    let s = NSSet(array: [str("\u{e9}"), str("e\u{301}")])
    r.record("count", s.count)
}
