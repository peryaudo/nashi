// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Retry is Equatable when its upstream is, with ==.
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
    func generic<U: Publisher & Equatable>(_ u: U) -> Bool { Publishers.Retry(upstream: u, retries: 1) == Publishers.Retry(upstream: u, retries: 1) }
    _ = generic(Just(1))
    let op: (Publishers.Retry<Just<Int>>, Publishers.Retry<Just<Int>>) -> Bool = (==)
    _ = op

    r.record("compiles", true)
}
