// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_reference_string_alias_0(_ r: Recorder) {
    let set = NSCharacterSet(charactersInString: "ab")
    r.record("membership", "abc".unicodeScalars.map { set.longCharacterIsMember($0.value) })
}
