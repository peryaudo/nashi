// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.isEqual(to:), in another form than the public probe compile_NSAttributedString_isEqual_to.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_isEqual_to_other(_ r: Recorder) {
    let s = NSAttributedString(string: "xyz")
    let b: Bool = s.isEqual(to: s)
    _ = b
    r.record("compiled", true)
}
