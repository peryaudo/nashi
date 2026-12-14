// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d16_index_unicodescalar_after(_ r: Recorder) {
    var value = AttributedString("e\u{301}bc")
    let boundary = value.index(afterCharacter: value.startIndex)
    value[boundary...].replacementIndex = 1

    let index = value.index(afterUnicodeScalar: value.startIndex)
    r.record("offset", value.unicodeScalars.distance(from: value.startIndex, to: index))
}
