// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.+(_:_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_add_string(_ r: Recorder) {
    let signature: (AttributedString, AttributedString) -> AttributedString = { $0 + $1 }
    _ = signature
    r.record("compiled", true)
}
