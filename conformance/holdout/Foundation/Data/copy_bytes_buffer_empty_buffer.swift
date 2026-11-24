// SPDX-License-Identifier: Apache-2.0
// A buffer without room returns 0.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_buffer_empty_buffer(_ r: Recorder) {
    let d = Data([1, 2, 3])
    var out = [UInt8]()
    let n: Int = out.withUnsafeMutableBufferPointer { d.copyBytes(to: $0, from: nil) }
    r.record("copied", n)
}
