// SPDX-License-Identifier: Apache-2.0
// Unspecified (N6): whether copy() of a converted 100-byte Data(repeating:count:) is the same object.
import Foundation
import ProbeKit

func probe_Foundation_Data_bridge_copy_identity_repeating(_ r: Recorder) {
    let d = Data(repeating: 1, count: 100)
    let n = d as NSData
    let c = n.copy() as AnyObject
    withExtendedLifetime((d, n, c)) {
        r.record("sameObject", c === n)
    }
}
