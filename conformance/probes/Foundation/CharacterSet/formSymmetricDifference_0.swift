// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_formSymmetricDifference_0(_ r: Recorder) {
    var result: CharacterSet = CharacterSet(charactersIn: "ab")
    result.formSymmetricDifference(CharacterSet(charactersIn: "bc"))
    r.record("membership", "abc!".unicodeScalars.map { result.contains($0) })
}
