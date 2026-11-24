// SPDX-License-Identifier: Apache-2.0
// Compile probe: the deprecated init(bytes:) with any sequence of bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_init_bytes_sequence(_ r: Recorder) {
    func make<S>(_ s: S) -> Data where S: Sequence, S.Element == UInt8 { Data(bytes: s) }
    let f: (AnySequence<UInt8>) -> Data = { make($0) }
    _ = f
    r.record("compiles", true)
}
