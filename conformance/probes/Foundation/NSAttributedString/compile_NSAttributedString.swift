// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString(_ r: Recorder) {
    let s: NSAttributedString = NSAttributedString(string: "a")
    let o: NSObject = s
    _ = o
    r.record("compiled", true)
}
