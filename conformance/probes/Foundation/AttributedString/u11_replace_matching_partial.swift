// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u11_replace_matching_partial(_ r: Recorder) {
    var value = AttributedString(
        "abc", attributes: AttributeContainer[dynamicMember: \.languageIdentifier]("en").replacementIndex(1))
    let required = AttributeContainer[dynamicMember: \.languageIdentifier]("en").alternateDescription(
        "missing")
    value.replaceAttributes(required, with: AttributeContainer[dynamicMember: \.languageIdentifier]("ja"))
    r.record("language", value.languageIdentifier)
    r.record("index", value.replacementIndex)
}
