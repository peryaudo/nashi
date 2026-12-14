// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer.subscript(dynamicMember:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_subscript_dynamicMember_builder(
    _ r: Recorder
) {
    let signature:
        (
            AttributeContainer,
            KeyPath<AttributeDynamicLookup, AttributeScopes.FoundationAttributes.LinkAttribute>
        ) -> AttributeContainer.Builder<AttributeScopes.FoundationAttributes.LinkAttribute> = {
            $0[dynamicMember: $1]
        }
    _ = signature
    r.record("compiled", true)
}
