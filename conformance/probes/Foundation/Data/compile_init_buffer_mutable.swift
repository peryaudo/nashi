// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(buffer:) with an UnsafeMutableBufferPointer of any element type.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_init_buffer_mutable(_ r: Recorder) {
    func make<SourceType>(_ b: UnsafeMutableBufferPointer<SourceType>) -> Data { Data(buffer: b) }
    let f: (UnsafeMutableBufferPointer<Double>) -> Data = { make($0) }
    _ = f
    r.record("compiles", true)
}
