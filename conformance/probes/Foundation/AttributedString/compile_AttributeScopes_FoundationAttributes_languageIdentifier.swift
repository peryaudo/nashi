// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeScopes.FoundationAttributes.languageIdentifier.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeScopes_FoundationAttributes_languageIdentifier(
    _ r: Recorder
) {
    let signature:
        (AttributeScopes.FoundationAttributes) ->
            AttributeScopes.FoundationAttributes.LanguageIdentifierAttribute = { $0.languageIdentifier }
    _ = signature
    r.record("compiled", true)
}
