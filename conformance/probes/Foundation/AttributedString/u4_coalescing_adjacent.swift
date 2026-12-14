// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u4_coalescing_adjacent(_ r: Recorder) {
    var value = AttributedString("abc")
    let middle = value.index(afterCharacter: value.startIndex)
    let last = value.index(beforeCharacter: value.endIndex)
    value[..<middle].languageIdentifier = "en"
    value[middle...].languageIdentifier = "en"
    r.record("lengths", value.runs.map { value[$0.range].characters.count })
}
