// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the index passed for the region of a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_enumerate_bytes_slice_index(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    var indexes: [Int] = []
    var seen: [UInt8] = []
    d[2..<5].enumerateBytes { buffer, index, _ in
        indexes.append(index)
        seen.append(contentsOf: buffer)
    }
    r.record("indexes", indexes)
    r.record("seen", seen)
}
