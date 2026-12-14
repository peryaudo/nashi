// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.init(from:configuration:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_init_from_configuration(_ r: Recorder) {
    let signature: (any Decoder, AttributeScopeCodableConfiguration) throws -> AttributedString =
        AttributedString.init(from:configuration:)
    _ = signature
    r.record("compiled", true)
}
