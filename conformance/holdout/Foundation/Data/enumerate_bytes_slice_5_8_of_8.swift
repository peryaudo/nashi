// SPDX-License-Identifier: Apache-2.0
// Unspecified (N12): the buffer and index enumerateBytes passes for the slice 5..<8 of eight bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_enumerate_bytes_slice_5_8_of_8(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6, 7, 8])
    var indexes: [Int] = []
    var sizes: [Int] = []
    var seen: [UInt8] = []
    d[5..<8].enumerateBytes { buffer, index, _ in
        indexes.append(index)
        sizes.append(buffer.count)
        seen.append(contentsOf: buffer)
    }
    r.record("indexes", indexes)
    r.record("sizes", sizes)
    r.record("seen", seen)
}
