// SPDX-License-Identifier: Apache-2.0
// Interaction: a slice cast to NSData holds only the slice's bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_bridge_slice_as_nsdata(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let n = d[1..<4] as NSData
    r.record("length", n.length)
    r.record("firstByte", n.bytes.load(as: UInt8.self))
}
