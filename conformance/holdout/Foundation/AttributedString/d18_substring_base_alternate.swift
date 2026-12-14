// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d18_substring_base_alternate(_ r: Recorder) {
    var value = AttributedString("abcdef")
    let middle = value.index(value.startIndex, offsetByCharacters: 3)
    value[..<middle].languageIdentifier = "en"
    value[middle...].languageIdentifier = "fr"

    let slice = value[value.index(afterCharacter: middle)...]
    r.record("base", slice.base == value)
    r.record("text", String(slice.characters))
}
