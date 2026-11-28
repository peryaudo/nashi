// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.PrefixUntilOutput.init(upstream:other:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_PrefixUntilOutput_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, PassthroughSubject<String, Never>) -> Publishers.PrefixUntilOutput<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Never>> = Publishers.PrefixUntilOutput<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Never>>.init(upstream:other:)
    _ = make
    r.record("compiles", true)
}
