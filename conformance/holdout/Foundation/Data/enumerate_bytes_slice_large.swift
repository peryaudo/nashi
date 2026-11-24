// SPDX-License-Identifier: Apache-2.0
// enumerateBytes on a slice of a 300-byte buffer: the indexes and sizes passed.
import Foundation
import ProbeKit

func probe_Foundation_Data_enumerate_bytes_slice_large(_ r: Recorder) {
    let d = Data((0..<300).map { UInt8($0 % 256) })
    var indexes: [Int] = []
    var sizes: [Int] = []
    var first: [UInt8] = []
    d[100..<250].enumerateBytes { buffer, index, _ in
        indexes.append(index)
        sizes.append(buffer.count)
        if let b = buffer.first { first.append(b) }
    }
    r.record("indexes", indexes)
    r.record("sizes", sizes)
    r.record("first", first)
}
