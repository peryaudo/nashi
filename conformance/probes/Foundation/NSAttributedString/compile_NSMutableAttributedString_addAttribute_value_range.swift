// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString.addAttribute(_:value:range:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_addAttribute_value_range(_ r: Recorder) {
    let f: (NSMutableAttributedString) -> (NSAttributedString.Key, Any, NSRange) -> Void = NSMutableAttributedString.addAttribute(_:value:range:)
    _ = f
    r.record("compiled", true)
}
