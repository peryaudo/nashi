// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeScopes.FoundationAttributes.ReplacementIndexAttribute.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeScopes_FoundationAttributes_ReplacementIndexAttribute(
    _ r: Recorder
) {
    let type: Any.Type = AttributeScopes.FoundationAttributes.ReplacementIndexAttribute.self
    _ = type
    r.record("compiled", true)
}
