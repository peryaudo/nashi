// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u25_copy_on_write_attribute(_ r: Recorder) {
    var value = AttributedString("abcdef")
    let middle = value.index(value.startIndex, offsetByCharacters: 3)
    value[..<middle].languageIdentifier = "en"
    value[middle...].languageIdentifier = "fr"

    var copy = value
    copy.languageIdentifier = "ja"
    r.record("original", String(value.characters))
    r.record("originalLanguages", value.runs.map { $0.languageIdentifier })
    r.record("copy", String(copy.characters))
    r.record("copyLanguages", copy.runs.map { $0.languageIdentifier })
}
