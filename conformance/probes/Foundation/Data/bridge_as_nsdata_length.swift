// SPDX-License-Identifier: Apache-2.0
// ReferenceConvertible: a Data cast to NSData has the same length and bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_bridge_as_nsdata_length(_ r: Recorder) {
    let d = Data([1, 2, 3, 4])
    let n = d as NSData
    r.record("length", n.length)
    r.record("lastByte", n.bytes.load(fromByteOffset: 3, as: UInt8.self))
}
