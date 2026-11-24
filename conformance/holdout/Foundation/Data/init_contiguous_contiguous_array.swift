// SPDX-License-Identifier: Apache-2.0
// init(_:) with a ContiguousArray.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_contiguous_contiguous_array(_ r: Recorder) {
    func make(_ e: some ContiguousBytes & Sequence<UInt8>) -> Data { Data(e) }
    let d = make(ContiguousArray<UInt8>([4, 5, 6, 7]))
    r.record("bytes", Array(d))
}
