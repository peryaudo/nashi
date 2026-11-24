// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the closure is called for an empty Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_enumerate_bytes_empty(_ r: Recorder) {
    var calls = 0
    var sizes: [Int] = []
    Data().enumerateBytes { buffer, _, _ in
        calls += 1
        sizes.append(buffer.count)
    }
    r.record("calls", calls)
    r.record("sizes", sizes)
}
