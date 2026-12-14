// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_formIntersection_0(_ r: Recorder) {
    var result: CharacterSet = CharacterSet(charactersIn: "ab")
    result.formIntersection(CharacterSet(charactersIn: "bc"))
    r.record("membership", "abc!".unicodeScalars.map { result.contains($0) })
}
