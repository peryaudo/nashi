// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol.subscript(dynamicMember:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringProtocol_subscript_dynamicMember_scope(
    _ r: Recorder
) {
    func check<T: AttributedStringProtocol>(
        _ x: inout T, _ key: KeyPath<AttributeScopes, AttributeScopes.FoundationAttributes.Type>,
        _ value: ScopedAttributeContainer<AttributeScopes.FoundationAttributes>
    ) -> ScopedAttributeContainer<AttributeScopes.FoundationAttributes> {
        let original: ScopedAttributeContainer<AttributeScopes.FoundationAttributes> = x[dynamicMember: key]
        x[dynamicMember: key] = value
        return original
    }
    r.record("compiled", true)
}
