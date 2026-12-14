// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_subtract_0(_ r: Recorder) {
    var result: CharacterSet = CharacterSet(charactersIn: "ab")
    result.subtract(CharacterSet(charactersIn: "bc"))
    r.record("membership", "abc!".unicodeScalars.map { result.contains($0) })
}
