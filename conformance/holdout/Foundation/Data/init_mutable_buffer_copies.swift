// SPDX-License-Identifier: Apache-2.0
// A write through the mutable buffer after the copy is not seen.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_mutable_buffer_copies(_ r: Recorder) {
    var source: [UInt8] = [1, 2, 3]
    let d = source.withUnsafeMutableBufferPointer { b -> Data in
        let made = Data(buffer: b)
        b[1] = 77
        return made
    }
    r.record("bytes", Array(d))
    r.record("source", source)
}
