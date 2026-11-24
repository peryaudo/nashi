// SPDX-License-Identifier: Apache-2.0
// Interaction: the deprecated init(bytes:) with a lazily mapped sequence.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_sequence_lazy(_ r: Recorder) {
    func make<S: Sequence>(_ s: S) -> Data where S.Element == UInt8 { Data(bytes: s) }
    let d = make([1, 2, 3].lazy.map { UInt8($0 * 10) })
    r.record("bytes", Array(d))
}
