// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.init(stringLiteral:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_init_stringLiteral(_ r: Recorder) {
    let signature: (String) -> AttributedString = AttributedString.init(stringLiteral:)
    _ = signature
    r.record("compiled", true)
}
