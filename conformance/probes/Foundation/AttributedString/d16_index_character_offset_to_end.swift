// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d16_index_character_offset_to_end(_ r: Recorder) {
    let value = AttributedString("👩‍🔬z")
    let index = value.index(value.startIndex, offsetByCharacters: value.characters.count)
    r.record("reachesEnd", index == value.endIndex)
}
