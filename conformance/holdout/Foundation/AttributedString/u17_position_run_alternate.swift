// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u17_position_run_alternate(_ r: Recorder) {
    var value = AttributedString("abcdef")
    let middle = value.index(value.startIndex, offsetByCharacters: 3)
    value[..<middle].languageIdentifier = "en"
    value[middle...].languageIdentifier = "fr"

    let inside = value.index(afterCharacter: value.startIndex)
    let position = value.index(afterCharacter: inside)
    let run = value[inside..<middle].runs[position]
    r.record("text", String(value[run.range].characters))
    r.record("language", run.languageIdentifier)
}
