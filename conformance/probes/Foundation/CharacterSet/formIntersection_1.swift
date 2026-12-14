// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_formIntersection_1(_ r: Recorder) {
    var result: CharacterSet = CharacterSet()
    result.formIntersection(CharacterSet())
    r.record("membership", "a".unicodeScalars.map { result.contains($0) })
}
