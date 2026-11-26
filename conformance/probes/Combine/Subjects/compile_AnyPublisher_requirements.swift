// SPDX-License-Identifier: Apache-2.0
// Compile probe: the members of AnyPublisher that its conformances require.
import Combine
import ProbeKit

func probe_Combine_Subjects_compile_AnyPublisher_requirements(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    typealias Tested = AnyPublisher<Int, Failed>
    let description: (Tested) -> String = { $0.description }
    let playground: (Tested) -> Any = { $0.playgroundDescription }
    func attach<S: Subscriber>(_ publisher: Tested, _ subscriber: S) where S.Input == Int, S.Failure == Failed {
        publisher.receive(subscriber: subscriber)
    }
    _ = (description, playground)
    r.record("compiles", true)
}
