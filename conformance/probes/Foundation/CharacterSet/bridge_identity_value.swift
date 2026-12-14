// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_bridge_identity_value(_ r: Recorder) {
    let value = CharacterSet(charactersIn: "a")
    let first = value as NSCharacterSet
    let second = value as NSCharacterSet
    r.record("sameFirstAndSecond", first === second)
    r.record("castsToMutable", first is NSMutableCharacterSet)
    let copy = first.mutableCopy() as! NSMutableCharacterSet
    r.record("copyIsDistinct", copy !== first)
    copy.addCharacters(in: "!")
    let third = value as NSCharacterSet
    r.record("sameFirstAndThird", first === third)
    r.record("membershipAfterCopyMutation", [value.contains("!"), first.characterIsMember(33),
                                            second.characterIsMember(33), third.characterIsMember(33),
                                            copy.characterIsMember(33)])
}
