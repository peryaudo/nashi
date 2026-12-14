// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d12_view_append_empty(_ r: Recorder) {
    var value = AttributedString("abcdef")
    let middle = value.index(value.startIndex, offsetByCharacters: 3)
    value[..<middle].languageIdentifier = "en"
    value[middle...].languageIdentifier = "fr"

    value.characters.append(contentsOf: "")
    r.record("texts", value.runs.map { String(value[$0.range].characters) })
    r.record("languages", value.runs.map { $0.languageIdentifier })
}
