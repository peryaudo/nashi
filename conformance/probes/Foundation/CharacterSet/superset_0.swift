// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_superset_0(_ r: Recorder) {
    let left: CharacterSet = .decimalDigits
    let right: CharacterSet = CharacterSet(charactersIn: "0123")
    r.record("value", left.isSuperset(of: right))
    r.record("reference", (left as NSCharacterSet).isSuperset(of: right))
    r.record("subset", right.isSubset(of: left))
    r.record("empty", right.isEmpty)
}
