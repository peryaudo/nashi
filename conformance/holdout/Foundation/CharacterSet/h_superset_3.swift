// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_superset_3(_ r: Recorder) {
    let left: CharacterSet = CharacterSet(charactersIn: "abc")
    let right: CharacterSet = CharacterSet(charactersIn: "bd")
    r.record("value", left.isSuperset(of: right))
    r.record("reference", (left as NSCharacterSet).isSuperset(of: right))
    r.record("subset", right.isSubset(of: left))
    r.record("empty", right.isEmpty)
}
