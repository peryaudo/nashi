// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString.removeAttribute(_:range:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_removeAttribute_range(_ r: Recorder) {
    let f: (NSMutableAttributedString) -> (NSAttributedString.Key, NSRange) -> Void = NSMutableAttributedString.removeAttribute(_:range:)
    _ = f
    r.record("compiled", true)
}
