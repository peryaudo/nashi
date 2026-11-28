// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.SwitchToLatest with its generic parameters and their constraints.
import Combine
import ProbeKit

func probe_Combine_Flattening_compile_type_SwitchToLatest(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<P: Publisher, U: Publisher>(_: P.Type, _: U.Type) -> Int where P == U.Output, P.Failure == U.Failure { size(Publishers.SwitchToLatest<P, U>.self) }
    _ = generic(Just<Int>.self, Just<Just<Int>>.self) >= 0
    r.record("compiles", true)
}
