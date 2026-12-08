// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.attributes(at:longestEffectiveRange:in:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_attributes_at_longestEffectiveRange_in(_ r: Recorder) {
    let f: (NSAttributedString) -> (Int, NSRangePointer?, NSRange) -> [NSAttributedString.Key: Any] = NSAttributedString.attributes(at:longestEffectiveRange:in:)
    _ = f
    r.record("compiled", true)
}
