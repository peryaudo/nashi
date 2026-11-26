// SPDX-License-Identifier: Apache-2.0
// sink(receiveCompletion:receiveValue:) on an Empty that does not complete runs neither closure.
import Combine
import ProbeKit

func probe_Combine_Sink_sink_method_empty_never_completes(_ r: Recorder) {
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
    let cancellable = Empty<Int, Never>(completeImmediately: false).sink(receiveCompletion: { log.events.append(name($0)) }, receiveValue: { log.events.append("value \($0)") })
    r.record("events", log.events)
    withExtendedLifetime(cancellable) {}
}
