// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_letters_independence(_ r: Recorder) {
    let first = NSMutableCharacterSet.letter()
    let second = NSMutableCharacterSet.letter()
    let original = CharacterSet.letters.contains("a")
    if original {
        first.removeCharacters(in: "a")
    } else {
        first.addCharacters(in: "a")
    }
    r.record("distinct", first !== second)
    r.record("membership", [first.characterIsMember(97), second.characterIsMember(97), CharacterSet.letters.contains("a")])
}
