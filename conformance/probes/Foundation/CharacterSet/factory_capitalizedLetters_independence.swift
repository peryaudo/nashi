// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_capitalizedLetters_independence(_ r: Recorder) {
    let first = NSMutableCharacterSet.capitalizedLetter()
    let second = NSMutableCharacterSet.capitalizedLetter()
    let original = CharacterSet.capitalizedLetters.contains("a")
    if original {
        first.removeCharacters(in: "a")
    } else {
        first.addCharacters(in: "a")
    }
    r.record("distinct", first !== second)
    r.record("membership", [first.characterIsMember(97), second.characterIsMember(97), CharacterSet.capitalizedLetters.contains("a")])
}
