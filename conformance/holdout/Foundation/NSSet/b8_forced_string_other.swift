// SPDX-License-Identifier: Apache-2.0
// B8: an NSSet of the NSStrings U+00F1 and n U+0303 cast as! Set<String>: count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_b8_forced_string_other(_ r: Recorder) {
    let s = NSSet(array: [str("\u{f1}"), str("n\u{303}")])
    let x = s as! Set<String>
    r.record("nsset_count", s.count)
    r.record("count", x.count)
}
