// SPDX-License-Identifier: Apache-2.0
// Unspecified (N6): whether copy() of a converted 200-byte Data made from an array is the same object.
import Foundation
import ProbeKit

func probe_Foundation_Data_bridge_copy_identity_from_array(_ r: Recorder) {
    let d = Data([UInt8](repeating: 3, count: 200))
    let n = d as NSData
    let c = n.copy() as AnyObject
    withExtendedLifetime((d, n, c)) {
        r.record("sameObject", c === n)
    }
}
