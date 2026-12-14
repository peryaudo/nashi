// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.subscript(dynamicMember:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_subscript_dynamicMember_scope(_ r: Recorder) {
    let signature:
        (AttributedString, KeyPath<AttributeScopes, AttributeScopes.FoundationAttributes.Type>) ->
            ScopedAttributeContainer<AttributeScopes.FoundationAttributes> = { $0[dynamicMember: $1] }
    _ = signature
    let setter:
        (
            inout AttributedString, KeyPath<AttributeScopes, AttributeScopes.FoundationAttributes.Type>,
            ScopedAttributeContainer<AttributeScopes.FoundationAttributes>
        ) -> Void = { $0[dynamicMember: $1] = $2 }
    _ = setter
    r.record("compiled", true)
}
