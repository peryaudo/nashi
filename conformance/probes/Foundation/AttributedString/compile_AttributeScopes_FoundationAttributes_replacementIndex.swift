// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeScopes.FoundationAttributes.replacementIndex.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeScopes_FoundationAttributes_replacementIndex(
    _ r: Recorder
) {
    let signature:
        (AttributeScopes.FoundationAttributes) ->
            AttributeScopes.FoundationAttributes.ReplacementIndexAttribute = { $0.replacementIndex }
    _ = signature
    r.record("compiled", true)
}
