// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer.subscript(dynamicMember:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_subscript_dynamicMember_static_builder(
    _ r: Recorder
) {
    let signature:
        (KeyPath<AttributeDynamicLookup, AttributeScopes.FoundationAttributes.LinkAttribute>) ->
            AttributeContainer.Builder<AttributeScopes.FoundationAttributes.LinkAttribute> = {
                AttributeContainer[dynamicMember: $0]
            }
    _ = signature
    r.record("compiled", true)
}
