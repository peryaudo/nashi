// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeScopes.FoundationAttributes.LinkAttribute.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeScopes_FoundationAttributes_LinkAttribute(
    _ r: Recorder
) {
    let type: Any.Type = AttributeScopes.FoundationAttributes.LinkAttribute.self
    _ = type
    r.record("compiled", true)
}
