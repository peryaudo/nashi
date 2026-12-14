// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.append(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_append(_ r: Recorder) {
    let signature: (inout AttributedString, AttributedSubstring) -> Void = { $0.append($1) }
    _ = signature
    r.record("compiled", true)
}
