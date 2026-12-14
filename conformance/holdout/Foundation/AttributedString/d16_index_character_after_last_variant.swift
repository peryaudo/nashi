// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d16_index_character_after_last_variant(_ r: Recorder) {
    let value = AttributedString("xy🇯🇵")
    let last = value.characters.index(before: value.endIndex)
    r.record("reachesEnd", value.index(afterCharacter: last) == value.endIndex)
}
