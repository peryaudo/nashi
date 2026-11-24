// SPDX-License-Identifier: Apache-2.0
// The deprecated enumerateBytes(_:) passes the bytes of a contiguous buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_enumerate_bytes_basic(_ r: Recorder) {
    let d = Data([1, 2, 3])
    var calls = 0
    var seen: [UInt8] = []
    var indexes: [Int] = []
    d.enumerateBytes { buffer, index, _ in
        calls += 1
        seen.append(contentsOf: buffer)
        indexes.append(index)
    }
    r.record("calls", calls)
    r.record("seen", seen)
    r.record("indexes", indexes)
}
