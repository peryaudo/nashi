// SPDX-License-Identifier: Apache-2.0
// A range that ends 100 bytes past the end.
import Foundation
import ProbeKit

func probe_Foundation_Data_reset_bytes_beyond_end_large(_ r: Recorder) {
    var d = Data([7, 7, 7])
    d.resetBytes(in: 1..<103)
    r.record("count", d.count)
    r.record("first", d[0])
    r.record("restAllZero", d.dropFirst().allSatisfy { $0 == 0 })
}
