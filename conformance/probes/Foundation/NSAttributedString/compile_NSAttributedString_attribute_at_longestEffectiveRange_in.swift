// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.attribute(_:at:longestEffectiveRange:in:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_attribute_at_longestEffectiveRange_in(_ r: Recorder) {
    let f: (NSAttributedString) -> (NSAttributedString.Key, Int, NSRangePointer?, NSRange) -> Any? = NSAttributedString.attribute(_:at:longestEffectiveRange:in:)
    _ = f
    r.record("compiled", true)
}
