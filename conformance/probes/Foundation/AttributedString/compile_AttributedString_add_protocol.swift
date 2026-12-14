// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.+(_:_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_add_protocol(_ r: Recorder) {
    let signature: (AttributedString, AttributedSubstring) -> AttributedString = { $0 + $1 }
    _ = signature
    r.record("compiled", true)
}
