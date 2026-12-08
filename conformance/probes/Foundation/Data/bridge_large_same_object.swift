// SPDX-License-Identifier: Apache-2.0
// Unspecified (N6): whether two conversions of the same 100-byte Data give the same object.
import Foundation
import ProbeKit

func probe_Foundation_Data_bridge_large_same_object(_ r: Recorder) {
    let d = Data(repeating: 1, count: 100)
    let a = d as NSData
    let b = d as NSData
    withExtendedLifetime((d, a, b)) {
        r.record("sameObject", a === b)
    }
}
