// SPDX-License-Identifier: Apache-2.0
// Fail drives a type-erased subscriber made of closures.
import Combine
import ProbeKit

func probe_Combine_Sink_fail_any_subscriber_closures(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    final class Sn: Subscription {
        let log: Log
        let name: String
        init(_ log: Log, _ name: String) {
            self.log = log
            self.name = name
        }
        func request(_ demand: Subscribers.Demand) {
            log.events.append("\(name) request \(demand.max.map { String($0) } ?? "unlimited")")
        }
        func cancel() {
            log.events.append("\(name) cancel")
        }
    }
    struct Failed: Error, Equatable {
        var code: Int
    }
    func name<Failure: Error>(_ completion: Subscribers.Completion<Failure>) -> String {
        switch completion {
        case .finished: return "finished"
        case .failure(let error): return "failure \(error)"
        }
    }
    let log = Log()
    let subscriber = AnySubscriber<Int, Failed>(
        receiveSubscription: {
            log.events.append("subscription")
            $0.request(.unlimited)
        },
        receiveValue: {
            log.events.append("value \($0)")
            return .none
        },
        receiveCompletion: { log.events.append(name($0)) })
    Fail<Int, Failed>(error: Failed(code: 21)).subscribe(subscriber)
    r.record("events", log.events)
}
