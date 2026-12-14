// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.subscript(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_subscript(_ r: Recorder) {
    let signature: (inout AttributedString, Range<AttributedString.Index>, AttributedSubstring) -> Void = {
        $0[$1] = $2
    }
    _ = signature
    let getter: (AttributedString, Range<AttributedString.Index>) -> AttributedSubstring = { $0[$1] }
    _ = getter
    r.record("compiled", true)
}
