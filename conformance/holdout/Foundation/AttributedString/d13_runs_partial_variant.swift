// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d13_runs_partial_variant(_ r: Recorder) {
    var value = AttributedString("abcdefg")
    let middle = value.index(value.startIndex, offsetByCharacters: 3)
    value[..<middle].languageIdentifier = "en"
    value[middle...].languageIdentifier = "fr"

    value[..<middle].languageIdentifier = nil
    r.record("text", value.runs.map { String(value[$0.range].characters) })
    r.record(
        "key", value.runs.map { $0[AttributeScopes.FoundationAttributes.LanguageIdentifierAttribute.self] })
    r.record("dynamic", value.runs.map { $0.languageIdentifier })
    r.record("attributes", value.runs.map { $0.attributes.languageIdentifier })
}
