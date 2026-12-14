// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_mutable_remove_string_0(_ r: Recorder) {
    let set = NSMutableCharacterSet(charactersIn: "ab")
    set.removeCharacters(in: "bc")
    r.record("membership", "abbc!".unicodeScalars.map { set.longCharacterIsMember($0.value) })
}
