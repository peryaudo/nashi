// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d16_index_run_after(_ r: Recorder) {
    var value = AttributedString("abcd")
    let boundary = value.index(afterCharacter: value.startIndex)
    value[boundary...].replacementIndex = 1

    let index = value.index(afterRun: value.startIndex)
    r.record("offset", value.unicodeScalars.distance(from: value.startIndex, to: index))
}
