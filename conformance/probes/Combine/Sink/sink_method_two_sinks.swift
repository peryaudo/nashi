// SPDX-License-Identifier: Apache-2.0
// Two sinks on one Just each get the value and the completion.
import Combine
import ProbeKit

func probe_Combine_Sink_sink_method_two_sinks(_ r: Recorder) {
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
    let just = Just<Int>(7)
    let first = just.sink(receiveCompletion: { log.events.append("first " + name($0)) }, receiveValue: { log.events.append("first value \($0)") })
    let second = just.sink(receiveCompletion: { log.events.append("second " + name($0)) }, receiveValue: { log.events.append("second value \($0)") })
    r.record("events", log.events)
    withExtendedLifetime((first, second)) {}
}
