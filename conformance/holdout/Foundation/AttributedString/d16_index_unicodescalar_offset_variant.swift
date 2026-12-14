// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d16_index_unicodescalar_offset_variant(_ r: Recorder) {
    var value = AttributedString("a\u{301}bc")
    let boundary = value.index(afterCharacter: value.startIndex)
    value[boundary...].replacementIndex = 1

    let index = value.index(value.endIndex, offsetByUnicodeScalars: -1)
    r.record("offset", value.unicodeScalars.distance(from: value.startIndex, to: index))
}
