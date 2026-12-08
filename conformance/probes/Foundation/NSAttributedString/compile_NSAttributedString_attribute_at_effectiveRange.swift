// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.attribute(_:at:effectiveRange:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_attribute_at_effectiveRange(_ r: Recorder) {
    let f: (NSAttributedString) -> (NSAttributedString.Key, Int, NSRangePointer?) -> Any? = NSAttributedString.attribute(_:at:effectiveRange:)
    _ = f
    r.record("compiled", true)
}
