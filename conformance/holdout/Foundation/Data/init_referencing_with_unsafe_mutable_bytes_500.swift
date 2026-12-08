// SPDX-License-Identifier: Apache-2.0
// Interaction: withUnsafeMutableBytes on the only value made by Data(referencing:) of a 500-byte NSData, then the reference read.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_referencing_with_unsafe_mutable_bytes_500(_ r: Recorder) {
    let n = NSData(bytes: [UInt8](repeating: 5, count: 500), length: 500)
    var d = Data(referencing: n)
    d.withUnsafeMutableBytes { (b: UnsafeMutableRawBufferPointer) in
        b[250] = 1
    }
    withExtendedLifetime(n) {
        let p = n.bytes.assumingMemoryBound(to: UInt8.self)
        r.record("valueMiddle", d[250])
        r.record("referenceMiddle", p[250])
    }
}
