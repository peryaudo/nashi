// SPDX-License-Identifier: Apache-2.0
// A sink of Void takes receive() of the Subscriber protocol as one value.
import Combine
import ProbeKit

func probe_Combine_Sink_sink_void_input(_ r: Recorder) {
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
    var count = 0
    let sink = Subscribers.Sink<Void, Never>(receiveCompletion: { log.events.append(name($0)) }, receiveValue: { _ in count += 1 })
    sink.receive(subscription: Sn(log, "subscription"))
    let demand = sink.receive()
    _ = sink.receive()
    r.record("count", count)
    r.record("demand", text(demand))
}
