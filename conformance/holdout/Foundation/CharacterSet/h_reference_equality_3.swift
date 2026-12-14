// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_reference_equality_3(_ r: Recorder) {
    let left = NSCharacterSet(charactersIn: "xy")
    let right = NSMutableCharacterSet(charactersIn: "xy")
    r.record("equal", left.isEqual(right))
    r.record("equalHash", left.hash == right.hash)
    r.record("anyHashableBridge", AnyHashable(left) == AnyHashable(left as CharacterSet))
}
