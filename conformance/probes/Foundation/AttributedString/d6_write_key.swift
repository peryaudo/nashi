// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d6_write_key(_ r: Recorder) {
    let attributes = AttributeContainer.languageIdentifier("en")
    var value = AttributedString("abc", attributes: attributes)
    let middle = value.index(afterCharacter: value.startIndex)
    value[AttributeScopes.FoundationAttributes.LanguageIdentifierAttribute.self] = "fr"
    r.record("languages", value.runs.map { $0.languageIdentifier })
}
