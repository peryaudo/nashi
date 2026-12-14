// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_reference_string_alias_2(_ r: Recorder) {
    let set = NSCharacterSet(charactersInString: "e\u{301}\u{1F600}")
    r.record("membership", "eé\u{301}\u{1F600}".unicodeScalars.map { set.longCharacterIsMember($0.value) })
}
