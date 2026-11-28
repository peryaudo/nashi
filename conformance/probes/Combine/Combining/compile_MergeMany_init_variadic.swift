// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MergeMany.init(_:) takes any number of publishers of one type, none included.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_MergeMany_init_variadic(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func make(_ a: PassthroughSubject<Int, Oops>, _ b: PassthroughSubject<Int, Oops>) -> Publishers.MergeMany<PassthroughSubject<Int, Oops>> { Publishers.MergeMany(a, b) }
    func none() -> Publishers.MergeMany<PassthroughSubject<Int, Oops>> { Publishers.MergeMany<PassthroughSubject<Int, Oops>>() }
    r.record("compiles", true)
}
