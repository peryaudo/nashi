// SPDX-License-Identifier: Apache-2.0
// A sink subscribed to Fail gets the failure.
import Combine
import ProbeKit

func probe_Combine_Sink_sink_subscribe_fail(_ r: Recorder) {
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
    let sink = Subscribers.Sink<Int, Failed>(
        receiveCompletion: { log.events.append(name($0)) },
        receiveValue: { log.events.append("value \($0)") })
    Fail<Int, Failed>(error: Failed(code: 12)).subscribe(sink)
    r.record("events", log.events)
}
