// SPDX-License-Identifier: Apache-2.0
// init(_:) with an array of bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_contiguous_array(_ r: Recorder) {
    func make(_ e: some ContiguousBytes & Sequence<UInt8>) -> Data { Data(e) }
    let d = make([1, 2, 3] as [UInt8])
    r.record("bytes", Array(d))
    r.record("startIndex", d.startIndex)
}
