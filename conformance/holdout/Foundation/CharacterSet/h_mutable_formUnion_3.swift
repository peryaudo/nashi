// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_mutable_formUnion_3(_ r: Recorder) {
    let set = NSMutableCharacterSet(charactersIn: "xy")
    set.formUnion(with: CharacterSet(charactersIn: "yz"))
    r.record("membership", "xyyz!".unicodeScalars.map { set.longCharacterIsMember($0.value) })
}
