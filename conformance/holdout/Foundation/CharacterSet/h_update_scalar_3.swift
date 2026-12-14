// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_update_scalar_3(_ r: Recorder) {
    var set: CharacterSet = CharacterSet(charactersIn: "b").inverted
    let scalar: Unicode.Scalar = "b"
    let result = set.update(with: scalar)
    r.record("member", result.map { Int($0.value) })
    r.record("contains", set.contains(scalar))
}
