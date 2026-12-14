// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.removeSubrange(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_removeSubrange(_ r: Recorder) {
    let signature: (inout AttributedString, Range<AttributedString.Index>) -> Void = { $0.removeSubrange($1) }
    _ = signature
    r.record("compiled", true)
}
