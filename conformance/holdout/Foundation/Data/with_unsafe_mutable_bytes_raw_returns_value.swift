// SPDX-License-Identifier: Apache-2.0
// The closure's result is returned by the mutable form.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_mutable_bytes_raw_returns_value(_ r: Recorder) {
    var d = Data([4, 5, 6])
    let sum: Int = d.withUnsafeMutableBytes { (b: UnsafeMutableRawBufferPointer) in b.reduce(0) { $0 + Int($1) } }
    r.record("sum", sum)
}
