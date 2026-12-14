// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_remove_scalar_1(_ r: Recorder) {
    var set: CharacterSet = CharacterSet(charactersIn: "a")
    let scalar: Unicode.Scalar = "a"
    let result = set.remove(scalar)
    r.record("member", result.map { Int($0.value) })
    r.record("contains", set.contains(scalar))
}
