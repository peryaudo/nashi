// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString.setAttributes(_:range:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_setAttributes_range(_ r: Recorder) {
    let f: (NSMutableAttributedString) -> ([NSAttributedString.Key: Any]?, NSRange) -> Void = NSMutableAttributedString.setAttributes(_:range:)
    _ = f
    r.record("compiled", true)
}
