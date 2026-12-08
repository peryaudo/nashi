// SPDX-License-Identifier: Apache-2.0
// U25: mutableCopy() of an immutable attributed string is an NSMutableAttributedString.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u25_mutable_copy_class(_ r: Recorder) {
    let a = NSAttributedString(string: "abc")
    let c = a.mutableCopy() as AnyObject
    r.record("mutable", c is NSMutableAttributedString)
}
