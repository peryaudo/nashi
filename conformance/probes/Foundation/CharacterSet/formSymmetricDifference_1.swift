// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_formSymmetricDifference_1(_ r: Recorder) {
    var result: CharacterSet = CharacterSet()
    result.formSymmetricDifference(CharacterSet())
    r.record("membership", "a".unicodeScalars.map { result.contains($0) })
}
