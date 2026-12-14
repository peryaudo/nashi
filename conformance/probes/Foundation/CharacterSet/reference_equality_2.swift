// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_reference_equality_2(_ r: Recorder) {
    let left = NSCharacterSet(charactersIn: "a\u{1F600}")
    let right = NSMutableCharacterSet(charactersIn: "a\u{1F600}")
    r.record("equal", left.isEqual(right))
    r.record("equalHash", left.hash == right.hash)
    r.record("anyHashableBridge", AnyHashable(left) == AnyHashable(left as CharacterSet))
}
