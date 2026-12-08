// SPDX-License-Identifier: Apache-2.0
// Unspecified (N8): whether a 1000-byte NSData converted with as Data has its bytes at the reference's bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_bridge_from_nsdata_large_same_address(_ r: Recorder) {
    let n = NSData(bytes: [UInt8](repeating: 2, count: 1000), length: 1000)
    let d = n as Data
    withExtendedLifetime((n, d)) {
        let a: UnsafeRawPointer? = d.withUnsafeBytes { $0.baseAddress }
        r.record("sameAddress", a == UnsafeRawPointer(n.bytes))
        r.record("count", d.count)
    }
}
