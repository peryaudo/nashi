// SPDX-License-Identifier: Apache-2.0
// A subscriber that is a structure reaches receive(subscriber:) with its identifier.
import Combine
import ProbeKit

func probe_Combine_Protocols_subscribe_struct_subscriber(_ r: Recorder) {
    final class Log {
        var entries: [String] = []
        var identifiers: [CombineIdentifier] = []
        var types: [String] = []
    }
    struct Spy<Output, Failure: Error>: Publisher {
        let log: Log
        func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Output == S.Input {
            log.entries.append("receive(subscriber:)")
            log.identifiers.append(subscriber.combineIdentifier)
            log.types.append(String(describing: S.self))
        }
    }
    struct Plain: Subscriber {
        typealias Input = Int
        typealias Failure = Never
        let combineIdentifier = CombineIdentifier()
        func receive(subscription: any Subscription) {}
        func receive(_ input: Int) -> Subscribers.Demand { .none }
        func receive(completion: Subscribers.Completion<Never>) {}
    }
    let log = Log()
    let subscriber = Plain()
    Spy<Int, Never>(log: log).subscribe(subscriber)
    r.record("sameIdentifier", log.identifiers.map { $0 == subscriber.combineIdentifier })
    r.record("sameType", log.types.map { $0 == String(describing: Plain.self) })
}
