// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d14_key_runs_alternate(_ r: Recorder) {
    var value = AttributedString("abcdef")
    let middle = value.index(value.startIndex, offsetByCharacters: 3)
    value[..<middle].languageIdentifier = "en"
    value[middle...].languageIdentifier = "fr"

    value[middle...].replacementIndex = 3
    value[middle...].languageIdentifier = nil
    let byPath = value.runs[\.languageIdentifier]
    let byKey = value.runs[AttributeScopes.FoundationAttributes.LanguageIdentifierAttribute.self]
    r.record("values", byPath.map { $0.0 })
    r.record("text", byKey.map { String(value[$0.1].characters) })
}
