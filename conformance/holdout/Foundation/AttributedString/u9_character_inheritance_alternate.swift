// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u9_character_inheritance_alternate(_ r: Recorder) {
    var value = AttributedString("abcdef")
    let middle = value.index(value.startIndex, offsetByCharacters: 3)
    value[..<middle].languageIdentifier = "en"
    value[middle...].languageIdentifier = "fr"

    let position = value.index(beforeCharacter: value.endIndex)
    value.characters.insert("X", at: position)
    r.record("languages", value.runs.map { $0.languageIdentifier })
    r.record("text", value.runs.map { String(value[$0.range].characters) })
}
