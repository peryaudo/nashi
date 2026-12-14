// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.+=(_:_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_add_assign_protocol(_ r: Recorder) {
    let signature: (inout AttributedString, AttributedSubstring) -> Void = { $0 += $1 }
    _ = signature
    r.record("compiled", true)
}
