// SPDX-License-Identifier: Apache-2.0
// Interaction: the bytes are copied, so a later change of the source is not seen.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_buffer_copies(_ r: Recorder) {
    var source: [UInt8] = [1, 2, 3]
    let d = source.withUnsafeBufferPointer { Data(buffer: $0) }
    source[0] = 50
    r.record("bytes", Array(d))
}
