// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_whitespaces_independence(_ r: Recorder) {
    let first = NSMutableCharacterSet.whitespace()
    let second = NSMutableCharacterSet.whitespace()
    let original = CharacterSet.whitespaces.contains("a")
    if original {
        first.removeCharacters(in: "a")
    } else {
        first.addCharacters(in: "a")
    }
    r.record("distinct", first !== second)
    r.record("membership", [first.characterIsMember(97), second.characterIsMember(97), CharacterSet.whitespaces.contains("a")])
}
