// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.length, in another form than the public probe compile_NSAttributedString_length.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_length_other(_ r: Recorder) {
    let s = NSAttributedString(string: "xyz")
    let n: Int = s.length
    _ = n
    r.record("compiled", true)
}
