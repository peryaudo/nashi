// SPDX-License-Identifier: Apache-2.0
// L3: contains on a set whose one member is the NSString zz, asked with an NSMutableString of zz.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSMutableString of a Swift string.
private func mstr(_ s: String) -> NSMutableString { NSMutableString(string: s) }

func probe_Foundation_NSSet_l3_string_mutable_string_other(_ r: Recorder) {
    let s = NSSet(array: [str("zz")])
    r.record("contains", s.contains(mstr("zz")))
}
