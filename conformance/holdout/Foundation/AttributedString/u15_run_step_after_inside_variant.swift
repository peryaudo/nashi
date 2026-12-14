// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u15_run_step_after_inside_variant(_ r: Recorder) {
    var value = AttributedString("abcdefg")
    let middle = value.index(value.startIndex, offsetByCharacters: 3)
    value[..<middle].languageIdentifier = "en"
    value[middle...].languageIdentifier = "fr"

    let index = value.index(afterRun: value.index(afterCharacter: value.startIndex))
    r.record("offset", value.characters.distance(from: value.startIndex, to: index))
}
