// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeScopes.FoundationAttributes.alternateDescription.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeScopes_FoundationAttributes_alternateDescription(
    _ r: Recorder
) {
    let signature:
        (AttributeScopes.FoundationAttributes) ->
            AttributeScopes.FoundationAttributes.AlternateDescriptionAttribute = { $0.alternateDescription }
    _ = signature
    r.record("compiled", true)
}
