// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_mutable_string_0(_ r: Recorder) {
    let set = NSMutableCharacterSet(charactersIn: "ab")
    r.record("membership", "abc".unicodeScalars.map { set.longCharacterIsMember($0.value) })
}
