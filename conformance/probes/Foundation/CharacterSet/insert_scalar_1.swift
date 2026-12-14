// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_insert_scalar_1(_ r: Recorder) {
    var set: CharacterSet = CharacterSet(charactersIn: "a")
    let scalar: Unicode.Scalar = "a"
    let result = set.insert(scalar)
    r.record("inserted", result.inserted)
    r.record("member", Int(result.memberAfterInsert.value))
    r.record("contains", set.contains(scalar))
}
