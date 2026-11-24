// SPDX-License-Identifier: Apache-2.0
// init(_:) with a slice of an array takes the slice's bytes and starts at index 0.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_contiguous_array_slice(_ r: Recorder) {
    func make(_ e: some ContiguousBytes & Sequence<UInt8>) -> Data { Data(e) }
    let source: [UInt8] = [1, 2, 3, 4, 5]
    let d = make(source[2...])
    r.record("bytes", Array(d))
    r.record("startIndex", d.startIndex)
}
