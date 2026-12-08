// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.attributes(at:effectiveRange:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_attributes_at_effectiveRange(_ r: Recorder) {
    let f: (NSAttributedString) -> (Int, NSRangePointer?) -> [NSAttributedString.Key: Any] = NSAttributedString.attributes(at:effectiveRange:)
    _ = f
    r.record("compiled", true)
}
