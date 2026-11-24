// SPDX-License-Identifier: Apache-2.0
// init(buffer:) with a mutable buffer of bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_mutable_buffer_basic(_ r: Recorder) {
    var source: [UInt8] = [9, 8, 7]
    let d = source.withUnsafeMutableBufferPointer { Data(buffer: $0) }
    r.record("bytes", Array(d))
}
