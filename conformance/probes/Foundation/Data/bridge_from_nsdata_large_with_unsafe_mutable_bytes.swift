// SPDX-License-Identifier: Apache-2.0
// Interaction: withUnsafeMutableBytes on the only value made by `as Data` of a 1000-byte NSData, then the reference read.
import Foundation
import ProbeKit

func probe_Foundation_Data_bridge_from_nsdata_large_with_unsafe_mutable_bytes(_ r: Recorder) {
    let n = NSData(bytes: [UInt8](repeating: 2, count: 1000), length: 1000)
    var d = n as Data
    d.withUnsafeMutableBytes { (b: UnsafeMutableRawBufferPointer) in
        b[0] = 9
        b[999] = 7
    }
    withExtendedLifetime(n) {
        let p = n.bytes.assumingMemoryBound(to: UInt8.self)
        r.record("valueFirst", d.first)
        r.record("valueLast", d.last)
        r.record("referenceFirst", p[0])
        r.record("referenceLast", p[999])
        r.record("referenceLength", n.length)
    }
}
