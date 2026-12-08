// SPDX-License-Identifier: Apache-2.0
// Boundary: withUnsafeMutableBytes on the only value made by Data(referencing:) of a 3-byte NSData, then the reference read.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_referencing_small_with_unsafe_mutable_bytes(_ r: Recorder) {
    let n = NSData(bytes: [1, 2, 3] as [UInt8], length: 3)
    var d = Data(referencing: n)
    d.withUnsafeMutableBytes { (b: UnsafeMutableRawBufferPointer) in
        b[0] = 9
    }
    withExtendedLifetime(n) {
        let p = n.bytes.assumingMemoryBound(to: UInt8.self)
        r.record("value", Array(d))
        r.record("reference", [p[0], p[1], p[2]])
    }
}
