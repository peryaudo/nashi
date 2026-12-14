// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_mutable_formIntersection_1(_ r: Recorder) {
    let set = NSMutableCharacterSet(charactersIn: "")
    set.formIntersection(with: CharacterSet(charactersIn: ""))
    r.record("membership", "!".unicodeScalars.map { set.longCharacterIsMember($0.value) })
}
