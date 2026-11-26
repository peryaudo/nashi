// SPDX-License-Identifier: Apache-2.0
// A failure runs the completion closure with the error.
// The public set observes the same behavior with other inputs in sink_completion_failure_runs_closure.
import Combine
import ProbeKit

func probe_Combine_Sink_sink_completion_failure_runs_closure_other(_ r: Recorder) {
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
    enum Oops: Error, Equatable {
        case low
        case high
    }
    func name<Failure: Error>(_ completion: Subscribers.Completion<Failure>) -> String {
        switch completion {
        case .finished: return "finished"
        case .failure(let error): return "failure \(error)"
        }
    }
    let log = Log()
    let sink = Subscribers.Sink<Int, Oops>(
        receiveCompletion: { log.events.append(name($0)) },
        receiveValue: { log.events.append("value \($0)") })
    sink.receive(subscription: Sn(log, "subscription"))
    sink.receive(completion: .failure(.high))
    r.record("events", log.events)
}
