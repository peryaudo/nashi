// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_symmetricDifference_0(_ r: Recorder) {
    let left: CharacterSet = CharacterSet(charactersIn: "ab")
    let result = left.symmetricDifference(CharacterSet(charactersIn: "bc"))
    r.record("membership", "abc!".unicodeScalars.map { result.contains($0) })
}
