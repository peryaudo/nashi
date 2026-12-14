// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_bridge_copy_2(_ r: Recorder) {
    let mutable = NSMutableCharacterSet(charactersIn: "a\u{1F600}")
    let value = mutable as CharacterSet
    let immutable = mutable.copy() as! NSCharacterSet
    let copy = immutable.mutableCopy() as! NSMutableCharacterSet
    mutable.addCharacters(in: "!")
    r.record("bridgeIsMutable", (value as NSCharacterSet) is NSMutableCharacterSet)
    r.record("copyIsMutable", immutable is NSMutableCharacterSet)
    r.record("snapshotMembership", [value.contains("!"), immutable.characterIsMember(33), copy.characterIsMember(33), mutable.characterIsMember(33)])
}
