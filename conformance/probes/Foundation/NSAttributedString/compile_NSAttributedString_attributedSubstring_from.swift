// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.attributedSubstring(from:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_attributedSubstring_from(_ r: Recorder) {
    let f: (NSAttributedString) -> (NSRange) -> NSAttributedString = NSAttributedString.attributedSubstring(from:)
    _ = f
    r.record("compiled", true)
}
