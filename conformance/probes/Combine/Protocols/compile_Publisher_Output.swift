// SPDX-License-Identifier: Apache-2.0
// Compile probe: the associated type Output of Publisher.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Publisher_Output(_ r: Recorder) {
    struct Numbers: Publisher {
        typealias Output = Int
        typealias Failure = Never
        func receive<S>(subscriber: S) where S: Subscriber, Never == S.Failure, Int == S.Input {}
    }
    func output<T: Publisher>(_: T.Type) -> T.Output.Type { T.Output.self }
    let type: Int.Type = output(Numbers.self)
    _ = type
    r.record("compiles", true)
}
