// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedSubstring.replaceAttributes(_:with:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedSubstring_replaceAttributes_with(_ r: Recorder) {
    let signature: (inout AttributedSubstring, AttributeContainer, AttributeContainer) -> Void = {
        $0.replaceAttributes($1, with: $2)
    }
    _ = signature
    r.record("compiled", true)
}
