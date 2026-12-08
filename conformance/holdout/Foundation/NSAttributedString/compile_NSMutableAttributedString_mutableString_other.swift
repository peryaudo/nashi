// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString.mutableString, in another form than the public probe compile_NSMutableAttributedString_mutableString.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_mutableString_other(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "xyz")
    let s: NSMutableString = m.mutableString
    _ = s
    r.record("compiled", true)
}
