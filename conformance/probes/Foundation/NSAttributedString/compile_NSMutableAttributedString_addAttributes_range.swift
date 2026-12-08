// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString.addAttributes(_:range:) and the default of its dictionary: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_addAttributes_range(_ r: Recorder) {
    let f: (NSMutableAttributedString) -> ([NSAttributedString.Key: Any], NSRange) -> Void = NSMutableAttributedString.addAttributes(_:range:)
    let g: (NSMutableAttributedString) -> Void = { $0.addAttributes(range: NSRange(location: 0, length: 0)) }
    _ = (f, g)
    r.record("compiled", true)
}
