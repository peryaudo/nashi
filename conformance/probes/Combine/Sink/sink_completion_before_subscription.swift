// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what a sink does with a completion that arrives before any subscription, and with a subscription after it.
import Combine
import ProbeKit

func probe_Combine_Sink_sink_completion_before_subscription(_ r: Recorder) {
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
    func name<Failure: Error>(_ completion: Subscribers.Completion<Failure>) -> String {
        switch completion {
        case .finished: return "finished"
        case .failure(let error): return "failure \(error)"
        }
    }
    let log = Log()
    let sink = Subscribers.Sink<Int, Never>(
        receiveCompletion: { log.events.append(name($0)) },
        receiveValue: { log.events.append("value \($0)") })
    sink.receive(completion: .finished)
    sink.receive(subscription: Sn(log, "late"))
    _ = sink.receive(7)
    r.record("events", log.events)
}
