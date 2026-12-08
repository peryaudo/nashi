// SPDX-License-Identifier: Apache-2.0
// Unspecified (N6): whether two conversions of the same empty Data give the same object.
import Foundation
import ProbeKit

func probe_Foundation_Data_bridge_empty_same_object(_ r: Recorder) {
    let d = Data()
    let a = d as NSData
    let b = d as NSData
    withExtendedLifetime((d, a, b)) {
        r.record("sameObject", a === b)
    }
}
