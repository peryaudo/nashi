// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_uppercaseLetters_independence(_ r: Recorder) {
    let first = NSMutableCharacterSet.uppercaseLetter()
    let second = NSMutableCharacterSet.uppercaseLetter()
    let original = CharacterSet.uppercaseLetters.contains("a")
    if original {
        first.removeCharacters(in: "a")
    } else {
        first.addCharacters(in: "a")
    }
    r.record("distinct", first !== second)
    r.record("membership", [first.characterIsMember(97), second.characterIsMember(97), CharacterSet.uppercaseLetters.contains("a")])
}
