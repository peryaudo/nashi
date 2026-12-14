// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_subtracting_predefined(_ r: Recorder) {
    let set = CharacterSet.letters.subtracting(.lowercaseLetters)
    r.record("membership", "aA0".unicodeScalars.map { set.contains($0) })
}
