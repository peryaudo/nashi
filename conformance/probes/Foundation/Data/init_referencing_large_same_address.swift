// SPDX-License-Identifier: Apache-2.0
// Unspecified (N8): whether Data(referencing:) of a 1000-byte NSData has its bytes at the reference's bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_referencing_large_same_address(_ r: Recorder) {
    let n = NSData(bytes: [UInt8](repeating: 2, count: 1000), length: 1000)
    let d = Data(referencing: n)
    withExtendedLifetime((n, d)) {
        let a: UnsafeRawPointer? = d.withUnsafeBytes { $0.baseAddress }
        r.record("sameAddress", a == UnsafeRawPointer(n.bytes))
        r.record("count", d.count)
    }
}
