// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.replaceSubrange(_:with:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_replaceSubrange_with(_ r: Recorder) {
    let signature: (inout AttributedString, Range<AttributedString.Index>, AttributedSubstring) -> Void = {
        $0.replaceSubrange($1, with: $2)
    }
    _ = signature
    r.record("compiled", true)
}
