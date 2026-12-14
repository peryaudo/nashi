// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer.encode(to:configuration:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_encode_to_configuration(_ r: Recorder) {
    let signature: (AttributeContainer, any Encoder, AttributeScopeCodableConfiguration) throws -> Void = {
        try $0.encode(to: $1, configuration: $2)
    }
    _ = signature
    r.record("compiled", true)
}
