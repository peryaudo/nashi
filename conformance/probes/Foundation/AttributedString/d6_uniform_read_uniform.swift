// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d6_uniform_read_uniform(_ r: Recorder) {
    var value = AttributedString("abcd")
    let middle = value.index(value.startIndex, offsetByCharacters: 2)
    value[..<middle].languageIdentifier = "en"
    value[middle...].languageIdentifier = "en"
    r.record("key", value[AttributeScopes.FoundationAttributes.LanguageIdentifierAttribute.self])
    r.record("dynamic", value.languageIdentifier)
    r.record("scope", value.foundation.languageIdentifier)
}
