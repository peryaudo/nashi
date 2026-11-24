// SPDX-License-Identifier: Apache-2.0
// The deprecated init(bytes:) with a sequence that is no array.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_sequence_range(_ r: Recorder) {
    func make<S: Sequence>(_ s: S) -> Data where S.Element == UInt8 { Data(bytes: s) }
    let d = make(UInt8(3)...UInt8(6))
    r.record("bytes", Array(d))
}
