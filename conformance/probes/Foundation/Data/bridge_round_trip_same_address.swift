// SPDX-License-Identifier: Apache-2.0
// Unspecified (N7): whether a 100-byte Data converted to NSData and back has its bytes at the same address.
import Foundation
import ProbeKit

func probe_Foundation_Data_bridge_round_trip_same_address(_ r: Recorder) {
    let d = Data(repeating: 4, count: 100)
    let e = (d as NSData) as Data
    withExtendedLifetime((d, e)) {
        let a: UnsafeRawPointer? = d.withUnsafeBytes { $0.baseAddress }
        let b: UnsafeRawPointer? = e.withUnsafeBytes { $0.baseAddress }
        r.record("sameAddress", a == b)
        r.record("equal", d == e)
    }
}
