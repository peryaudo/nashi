// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the demand a sink returns from receive(_:).
import Combine
import ProbeKit

func probe_Combine_Sink_sink_receive_returns_demand(_ r: Recorder) {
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
    func text(_ demand: Subscribers.Demand) -> String {
        demand.max.map { String($0) } ?? "unlimited"
    }
    let log = Log()
    let sink = Subscribers.Sink<Int, Never>(
        receiveCompletion: { log.events.append(name($0)) },
        receiveValue: { log.events.append("value \($0)") })
    sink.receive(subscription: Sn(log, "subscription"))
    let first = sink.receive(7)
    let second = sink.receive(8)
    r.record("first", text(first))
    r.record("second", text(second))
}
