// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u15_run_step_before_inside(_ r: Recorder) {
    var value = AttributedString("abcdef")
    let middle = value.index(value.startIndex, offsetByCharacters: 3)
    value[..<middle].languageIdentifier = "en"
    value[middle...].languageIdentifier = "fr"

    let index = value.index(beforeRun: value.index(afterCharacter: middle))
    r.record("offset", value.characters.distance(from: value.startIndex, to: index))
}
