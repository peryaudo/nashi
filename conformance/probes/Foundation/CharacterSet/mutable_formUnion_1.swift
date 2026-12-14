// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_mutable_formUnion_1(_ r: Recorder) {
    let set = NSMutableCharacterSet(charactersIn: "")
    set.formUnion(with: CharacterSet(charactersIn: ""))
    r.record("membership", "!".unicodeScalars.map { set.longCharacterIsMember($0.value) })
}
