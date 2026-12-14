// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.init(from:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_init_from(_ r: Recorder) {
    let signature: (any Decoder) throws -> AttributedString = AttributedString.init(from:)
    _ = signature
    r.record("compiled", true)
}
