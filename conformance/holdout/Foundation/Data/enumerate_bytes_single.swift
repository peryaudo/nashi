// SPDX-License-Identifier: Apache-2.0
// enumerateBytes on one byte.
import Foundation
import ProbeKit

func probe_Foundation_Data_enumerate_bytes_single(_ r: Recorder) {
    var seen: [UInt8] = []
    var indexes: [Int] = []
    Data([200]).enumerateBytes { buffer, index, _ in
        seen.append(contentsOf: buffer)
        indexes.append(index)
    }
    r.record("seen", seen)
    r.record("indexes", indexes)
}
