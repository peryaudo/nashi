// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_intersection_1(_ r: Recorder) {
    let left: CharacterSet = CharacterSet()
    let result = left.intersection(CharacterSet())
    r.record("membership", "a".unicodeScalars.map { result.contains($0) })
}
