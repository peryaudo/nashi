// SPDX-License-Identifier: Apache-2.0
// Boundary: init(_:) with an empty array.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_contiguous_empty_array(_ r: Recorder) {
    func make(_ e: some ContiguousBytes & Sequence<UInt8>) -> Data { Data(e) }
    let d = make([UInt8]())
    r.record("count", d.count)
}
