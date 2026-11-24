// SPDX-License-Identifier: Apache-2.0
// The raw buffer of a slice of a 300-byte buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_bytes_raw_large_slice(_ r: Recorder) {
    let d = Data((0..<300).map { UInt8($0 % 256) })
    let info: [Int] = d[250..<290].withUnsafeBytes { (b: UnsafeRawBufferPointer) in [b.count, Int(b[0]), Int(b[b.count - 1])] }
    r.record("count", info[0])
    r.record("first", info[1])
    r.record("last", info[2])
}
