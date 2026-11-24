// SPDX-License-Identifier: Apache-2.0
// init(_:) with a slice from the end of a buffer: its bytes and indexes.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_data_of_slice_bytes(_ r: Recorder) {
    let source = Data([10, 20, 30, 40, 50, 60])
    let d = Data(source[4...])
    r.record("bytes", Array(d))
    r.record("startIndex", d.startIndex)
}
