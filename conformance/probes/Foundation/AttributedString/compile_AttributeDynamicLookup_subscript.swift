// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeDynamicLookup.subscript(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeDynamicLookup_subscript(_ r: Recorder) {
    let signature:
        (AttributeDynamicLookup, AttributeScopes.FoundationAttributes.LinkAttribute.Type) ->
            AttributeScopes.FoundationAttributes.LinkAttribute = { $0[$1] }
    _ = signature
    r.record("compiled", true)
}
