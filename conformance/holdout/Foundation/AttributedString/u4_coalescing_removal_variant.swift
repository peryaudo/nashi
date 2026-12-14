// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u4_coalescing_removal_variant(_ r: Recorder) {
    var value = AttributedString("abc")
    let middle = value.index(afterCharacter: value.startIndex)
    let last = value.index(beforeCharacter: value.endIndex)
    value[middle..<last].replacementIndex = 7
    value[middle..<last].replacementIndex = nil
    r.record("lengths", value.runs.map { value[$0.range].characters.count })
}
