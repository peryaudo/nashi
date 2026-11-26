// SPDX-License-Identifier: Apache-2.0
// Compile probe: the members of CurrentValueSubject that its conformances require.
import Combine
import ProbeKit

func probe_Combine_Subjects_compile_CurrentValueSubject_requirements(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    typealias Tested = CurrentValueSubject<Int, Failed>
    let value: (Tested) -> (Int) -> Void = Tested.send(_:)
    let subscription: (Tested) -> (any Subscription) -> Void = Tested.send(subscription:)
    let completion: (Tested) -> (Subscribers.Completion<Failed>) -> Void = Tested.send(completion:)
    func attach<S: Subscriber>(_ subject: Tested, _ subscriber: S) where S.Input == Int, S.Failure == Failed {
        subject.receive(subscriber: subscriber)
    }
    _ = (value, subscription, completion)
    r.record("compiles", true)
}
