// SPDX-License-Identifier: Apache-2.0
// Unspecified (N12): the buffer and index enumerateBytes passes for the slice 30..<40 of the bytes 0 to 39.
import Foundation
import ProbeKit

func probe_Foundation_Data_enumerate_bytes_slice_30_40_of_40(_ r: Recorder) {
    let d = Data((0..<40).map { UInt8($0) })
    var indexes: [Int] = []
    var sizes: [Int] = []
    var seen: [UInt8] = []
    d[30..<40].enumerateBytes { buffer, index, _ in
        indexes.append(index)
        sizes.append(buffer.count)
        seen.append(contentsOf: buffer)
    }
    r.record("indexes", indexes)
    r.record("sizes", sizes)
    r.record("seen", seen)
}
