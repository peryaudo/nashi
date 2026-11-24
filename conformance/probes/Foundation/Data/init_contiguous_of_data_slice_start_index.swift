// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the first index of a buffer made through the generic
// init(_:) from a slice of another buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_contiguous_of_data_slice_start_index(_ r: Recorder) {
    func make(_ e: some ContiguousBytes & Sequence<UInt8>) -> Data { Data(e) }
    let source = Data([1, 2, 3, 4, 5])
    let d = make(source[2..<4])
    r.record("startIndex", d.startIndex)
    r.record("endIndex", d.endIndex)
    r.record("bytes", Array(d))
}
