// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.encode(to:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_encode_to(_ r: Recorder) {
    let signature: (AttributedString, any Encoder) throws -> Void = { try $0.encode(to: $1) }
    _ = signature
    r.record("compiled", true)
}
