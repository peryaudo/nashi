// SPDX-License-Identifier: Apache-2.0
// C4: an object made by NSAttributedString(string:) is not an NSMutableAttributedString.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_c4_immutable_class(_ r: Recorder) {
    let s: AnyObject = NSAttributedString(string: "abc")
    r.record("mutable", s is NSMutableAttributedString)
}
