// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.replaceNil(with:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_replace_nil(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Publishers.Sequence<[Int?], Never> = ([1, nil, 3] as [Int?]).publisher.replaceNil(with: 0)
        _ = publisher
    }
    r.record("compiles", true)
}
