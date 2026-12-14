// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_bridge_mutated_factory(_ r: Recorder) {
    let mutable = NSMutableCharacterSet.letter()
    mutable.removeCharacters(in: "a")
    let value = mutable as CharacterSet
    r.record("membership", [value.contains("a"), value.contains("b"), CharacterSet.letters.contains("a")])
}
