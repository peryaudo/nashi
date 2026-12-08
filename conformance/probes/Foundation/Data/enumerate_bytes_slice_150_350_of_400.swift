// SPDX-License-Identifier: Apache-2.0
// Interaction: enumerateBytes over the slice 150..<350 of 400 bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_enumerate_bytes_slice_150_350_of_400(_ r: Recorder) {
    let d = Data((0..<400).map { UInt8($0 % 256) })
    var indexes: [Int] = []
    var sizes: [Int] = []
    var first: [UInt8] = []
    d[150..<350].enumerateBytes { buffer, index, _ in
        indexes.append(index)
        sizes.append(buffer.count)
        if let b = buffer.first { first.append(b) }
    }
    r.record("indexes", indexes)
    r.record("sizes", sizes)
    r.record("first", first)
}
