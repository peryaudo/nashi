// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeScopes.FoundationAttributes.ImageURLAttribute.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeScopes_FoundationAttributes_ImageURLAttribute(
    _ r: Recorder
) {
    let type: Any.Type = AttributeScopes.FoundationAttributes.ImageURLAttribute.self
    _ = type
    r.record("compiled", true)
}
