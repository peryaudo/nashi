// SPDX-License-Identifier: Apache-2.0
// Unspecified (N15): an append to the only value made by Data(referencing:) of a 1000-byte NSData, then the value and the reference read.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_referencing_large_append(_ r: Recorder) {
    let n = NSData(bytes: [UInt8](repeating: 2, count: 1000), length: 1000)
    var d = Data(referencing: n)
    d.append(9)
    withExtendedLifetime(n) {
        let p = n.bytes.assumingMemoryBound(to: UInt8.self)
        r.record("valueFirst", d.first)
        r.record("valueCount", d.count)
        r.record("referenceFirst", p[0])
        r.record("referenceLength", n.length)
    }
}
