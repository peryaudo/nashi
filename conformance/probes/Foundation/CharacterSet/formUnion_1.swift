// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_formUnion_1(_ r: Recorder) {
    var result: CharacterSet = CharacterSet()
    result.formUnion(CharacterSet())
    r.record("membership", "a".unicodeScalars.map { result.contains($0) })
}
