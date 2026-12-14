// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_mutable_formIntersection_0(_ r: Recorder) {
    let set = NSMutableCharacterSet(charactersIn: "ab")
    set.formIntersection(with: CharacterSet(charactersIn: "bc"))
    r.record("membership", "abbc!".unicodeScalars.map { set.longCharacterIsMember($0.value) })
}
