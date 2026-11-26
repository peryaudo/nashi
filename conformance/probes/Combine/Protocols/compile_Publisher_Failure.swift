// SPDX-License-Identifier: Apache-2.0
// Compile probe: the associated type Failure of Publisher, which is an Error.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Publisher_Failure(_ r: Recorder) {
    struct Numbers: Publisher {
        typealias Output = Int
        typealias Failure = Never
        func receive<S>(subscriber: S) where S: Subscriber, Never == S.Failure, Int == S.Input {}
    }
    func needError<E: Error>(_: E.Type) {}
    func failure<T: Publisher>(_: T.Type) -> T.Failure.Type {
        needError(T.Failure.self)
        return T.Failure.self
    }
    let type: Never.Type = failure(Numbers.self)
    _ = type
    r.record("compiles", true)
}
