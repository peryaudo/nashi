// SPDX-License-Identifier: Apache-2.0
// U35: two reads of mutableString give the same object or not.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u35_mutable_string_identity(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abcd")
    let a = m.mutableString
    let b = m.mutableString
    r.record("same", a === b)
}
