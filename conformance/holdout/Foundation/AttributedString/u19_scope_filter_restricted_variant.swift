// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u19_scope_filter_restricted_variant(_ r: Recorder) {
    struct ProbeScope: AttributeScope {
        let languageIdentifier: AttributeScopes.FoundationAttributes.LanguageIdentifierAttribute
    }
    let original = AttributedString(
        "abc", attributes: AttributeContainer[dynamicMember: \.languageIdentifier]("en").replacementIndex(8))
    let result = AttributedString(original, including: ProbeScope.self)
    r.record("language", result.languageIdentifier)
    r.record("index", result.replacementIndex)
}
