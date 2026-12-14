// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u16_slice_indices_changed_variant(_ r: Recorder) {
    var value = AttributedString("abcdef")
    let middle = value.index(value.startIndex, offsetByCharacters: 3)
    value[..<middle].languageIdentifier = "en"
    value[middle...].languageIdentifier = "fr"

    value[middle...].languageIdentifier = "it"
    let slice = value[middle...]
    r.record("sameStart", slice.startIndex == middle)
    r.record("sameEnd", slice.endIndex == value.endIndex)
    r.record("base", String(slice.base.characters))
    r.record("baseLanguages", slice.base.runs.map { $0.languageIdentifier })
}
