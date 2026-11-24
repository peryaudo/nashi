// SPDX-License-Identifier: Apache-2.0
// The deprecated init(bytes:) with a stride.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_sequence_stride(_ r: Recorder) {
    func make<S: Sequence>(_ s: S) -> Data where S.Element == UInt8 { Data(bytes: s) }
    let d = make(stride(from: UInt8(0), to: 10, by: 3))
    r.record("bytes", Array(d))
}
