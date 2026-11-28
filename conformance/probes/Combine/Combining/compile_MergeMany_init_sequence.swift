// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MergeMany.init(_:) takes a sequence whose elements are the publishers.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_MergeMany_init_sequence(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func make<S: Sequence>(_ sequence: S) -> Publishers.MergeMany<S.Element> where S.Element: Publisher { Publishers.MergeMany(sequence) }
    func array(_ publishers: [PassthroughSubject<Int, Oops>]) -> Publishers.MergeMany<PassthroughSubject<Int, Oops>> { Publishers.MergeMany(publishers) }
    r.record("compiles", true)
}
