// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeScopes.FoundationAttributes.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeScopes_FoundationAttributes(_ r: Recorder) {
    let type: Any.Type = AttributeScopes.FoundationAttributes.self
    _ = type
    r.record("compiled", true)
}
