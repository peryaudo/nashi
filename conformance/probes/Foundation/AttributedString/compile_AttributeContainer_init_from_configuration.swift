// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer.init(from:configuration:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_init_from_configuration(_ r: Recorder) {
    let signature: (any Decoder, AttributeScopeCodableConfiguration) throws -> AttributeContainer =
        AttributeContainer.init(from:configuration:)
    _ = signature
    r.record("compiled", true)
}
