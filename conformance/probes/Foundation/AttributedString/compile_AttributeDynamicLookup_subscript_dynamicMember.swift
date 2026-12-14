// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeDynamicLookup.subscript(dynamicMember:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeDynamicLookup_subscript_dynamicMember(_ r: Recorder) {
    let signature:
        (
            AttributeDynamicLookup,
            KeyPath<AttributeScopes.FoundationAttributes, AttributeScopes.FoundationAttributes.LinkAttribute>
        ) -> AttributeScopes.FoundationAttributes.LinkAttribute = { $0[dynamicMember: $1] }
    _ = signature
    r.record("compiled", true)
}
