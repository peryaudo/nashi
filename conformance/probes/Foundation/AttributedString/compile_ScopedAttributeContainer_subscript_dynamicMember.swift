// SPDX-License-Identifier: Apache-2.0
// Compile probe of ScopedAttributeContainer.subscript(dynamicMember:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_ScopedAttributeContainer_subscript_dynamicMember(_ r: Recorder)
{
    let signature:
        (
            ScopedAttributeContainer<AttributeScopes.FoundationAttributes>,
            KeyPath<AttributeScopes.FoundationAttributes, AttributeScopes.FoundationAttributes.LinkAttribute>
        ) -> URL? = { $0[dynamicMember: $1] }
    _ = signature
    let setter:
        (
            inout ScopedAttributeContainer<AttributeScopes.FoundationAttributes>,
            KeyPath<AttributeScopes.FoundationAttributes, AttributeScopes.FoundationAttributes.LinkAttribute>,
            URL?
        ) -> Void = { $0[dynamicMember: $1] = $2 }
    _ = setter
    r.record("compiled", true)
}
