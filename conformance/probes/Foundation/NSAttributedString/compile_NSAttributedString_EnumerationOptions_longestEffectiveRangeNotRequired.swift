// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.EnumerationOptions.longestEffectiveRangeNotRequired: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_EnumerationOptions_longestEffectiveRangeNotRequired(_ r: Recorder) {
    let o: NSAttributedString.EnumerationOptions = NSAttributedString.EnumerationOptions.longestEffectiveRangeNotRequired
    _ = o
    r.record("compiled", true)
}
