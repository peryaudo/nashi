// SPDX-License-Identifier: Apache-2.0
// The closure's result is returned.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_bytes_raw_returns_value(_ r: Recorder) {
    let d = Data([1, 2, 3, 4])
    let sum: Int = d.withUnsafeBytes { (b: UnsafeRawBufferPointer) in b.reduce(0) { $0 + Int($1) } }
    r.record("sum", sum)
}
