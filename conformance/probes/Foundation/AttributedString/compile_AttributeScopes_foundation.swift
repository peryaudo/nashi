// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeScopes.foundation.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeScopes_foundation(_ r: Recorder) {
    let signature: (AttributeScopes) -> AttributeScopes.FoundationAttributes.Type = { $0.foundation }
    _ = signature
    r.record("compiled", true)
}
