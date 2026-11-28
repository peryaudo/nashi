// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Retry is Equatable when its upstream is, with == of the type (Retry, Retry) -> Bool.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_Retry_equatable(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    func equatable<T: Equatable>(_: T.Type) {}
    equatable(Publishers.Retry<Just<Int>>.self)
    equatable(Publishers.Retry<Fail<Int, Oops>>.self)
    let equal: (Publishers.Retry<Just<Int>>, Publishers.Retry<Just<Int>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
