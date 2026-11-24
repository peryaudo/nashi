// SPDX-License-Identifier: Apache-2.0
// Boundary: the deprecated init(bytes:) with an empty sequence.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_sequence_empty(_ r: Recorder) {
    func make<S: Sequence>(_ s: S) -> Data where S.Element == UInt8 { Data(bytes: s) }
    let d = make(AnySequence<UInt8>([]))
    r.record("count", d.count)
}
