// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_bridge_identity_mutable_source(_ r: Recorder) {
    let input = NSMutableCharacterSet(charactersIn: "a")
    let value = input as CharacterSet
    let first = value as NSCharacterSet
    let second = value as NSCharacterSet
    r.record("sameFirstAndSecond", first === second)
    let mutable = first as? NSMutableCharacterSet
    r.record("returnedMutable", mutable != nil)
    mutable?.addCharacters(in: "!")
    let third = value as NSCharacterSet
    r.record("sameFirstAndThird", first === third)
    r.record("membershipAfterMutation", [value.contains("!"), first.characterIsMember(33),
                                        second.characterIsMember(33), third.characterIsMember(33)])
}
