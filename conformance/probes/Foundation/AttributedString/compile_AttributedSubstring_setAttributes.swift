// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedSubstring.setAttributes(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedSubstring_setAttributes(_ r: Recorder) {
    let signature: (inout AttributedSubstring, AttributeContainer) -> Void = { $0.setAttributes($1) }
    _ = signature
    r.record("compiled", true)
}
