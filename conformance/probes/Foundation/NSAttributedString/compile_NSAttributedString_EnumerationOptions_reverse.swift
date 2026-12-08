// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.EnumerationOptions.reverse: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_EnumerationOptions_reverse(_ r: Recorder) {
    let o: NSAttributedString.EnumerationOptions = NSAttributedString.EnumerationOptions.reverse
    _ = o
    r.record("compiled", true)
}
