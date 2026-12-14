// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer.subscript(dynamicMember:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_subscript_dynamicMember_key(_ r: Recorder) {
    let signature:
        (
            AttributeContainer,
            KeyPath<AttributeDynamicLookup, AttributeScopes.FoundationAttributes.LinkAttribute>
        ) -> URL? = { $0[dynamicMember: $1] }
    _ = signature
    let setter:
        (
            inout AttributeContainer,
            KeyPath<AttributeDynamicLookup, AttributeScopes.FoundationAttributes.LinkAttribute>, URL?
        ) -> Void = { $0[dynamicMember: $1] = $2 }
    _ = setter
    r.record("compiled", true)
}
