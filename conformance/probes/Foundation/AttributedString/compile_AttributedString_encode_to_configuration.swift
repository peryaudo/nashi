// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.encode(to:configuration:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_encode_to_configuration(_ r: Recorder) {
    let signature: (AttributedString, any Encoder, AttributeScopeCodableConfiguration) throws -> Void = {
        try $0.encode(to: $1, configuration: $2)
    }
    _ = signature
    r.record("compiled", true)
}
