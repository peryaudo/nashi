// SPDX-License-Identifier: Apache-2.0
// Interaction: the raw buffer of the slice 200..<260 of 400 bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_bytes_raw_slice_200_260_of_400(_ r: Recorder) {
    let d = Data((0..<400).map { UInt8($0 % 256) })
    let info: [Int] = d[200..<260].withUnsafeBytes { (b: UnsafeRawBufferPointer) in [b.count, Int(b[0]), Int(b[b.count - 1])] }
    r.record("count", info[0])
    r.record("first", info[1])
    r.record("last", info[2])
}
