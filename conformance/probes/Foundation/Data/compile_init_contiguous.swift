// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(_:) with contiguous bytes that are a sequence of bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_init_contiguous(_ r: Recorder) {
    func make(_ e: some ContiguousBytes & Sequence<UInt8>) -> Data { Data(e) }
    let f: ([UInt8]) -> Data = { make($0) }
    _ = f
    r.record("compiles", true)
}
