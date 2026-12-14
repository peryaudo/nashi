// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_insert_scalar_3(_ r: Recorder) {
    var set: CharacterSet = CharacterSet(charactersIn: "b").inverted
    let scalar: Unicode.Scalar = "b"
    let result = set.insert(scalar)
    r.record("inserted", result.inserted)
    r.record("member", Int(result.memberAfterInsert.value))
    r.record("contains", set.contains(scalar))
}
