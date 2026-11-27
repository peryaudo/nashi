// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.Contains with its generic parameter, whose upstream must have an Equatable output.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_type_Contains(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<U: Publisher>(_: U.Type) -> Int where U.Output: Equatable { size(Publishers.Contains<U>.self) }
    _ = generic(Just<Int>.self) >= 0
    r.record("compiles", true)
}
