// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_reference_equality_0(_ r: Recorder) {
    let left = NSCharacterSet(charactersIn: "ab")
    let right = NSMutableCharacterSet(charactersIn: "ab")
    r.record("equal", left.isEqual(right))
    r.record("equalHash", left.hash == right.hash)
    r.record("anyHashableBridge", AnyHashable(left) == AnyHashable(left as CharacterSet))
}
