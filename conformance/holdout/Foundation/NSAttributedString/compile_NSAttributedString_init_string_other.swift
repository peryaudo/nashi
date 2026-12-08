// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.init(string:), in another form than the public probe compile_NSAttributedString_init_string.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_init_string_other(_ r: Recorder) {
    let s = NSAttributedString(string: "xyz")
    let o: NSAttributedString = s
    _ = o
    r.record("compiled", true)
}
