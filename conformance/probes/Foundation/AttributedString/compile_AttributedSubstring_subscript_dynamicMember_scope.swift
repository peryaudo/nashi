// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedSubstring.subscript(dynamicMember:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedSubstring_subscript_dynamicMember_scope(
    _ r: Recorder
) {
    let signature:
        (AttributedSubstring, KeyPath<AttributeScopes, AttributeScopes.FoundationAttributes.Type>) ->
            ScopedAttributeContainer<AttributeScopes.FoundationAttributes> = { $0[dynamicMember: $1] }
    _ = signature
    let setter:
        (
            inout AttributedSubstring, KeyPath<AttributeScopes, AttributeScopes.FoundationAttributes.Type>,
            ScopedAttributeContainer<AttributeScopes.FoundationAttributes>
        ) -> Void = { $0[dynamicMember: $1] = $2 }
    _ = setter
    r.record("compiled", true)
}
