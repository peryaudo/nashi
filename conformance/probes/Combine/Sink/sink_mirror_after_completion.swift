// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the mirror of a sink after it received a completion.
import Combine
import ProbeKit

func probe_Combine_Sink_sink_mirror_after_completion(_ r: Recorder) {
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
    sink.receive(subscription: Sn(log, "subscription"))
    sink.receive(completion: .finished)
    let mirror = sink.customMirror
    r.record("labels", mirror.children.map { $0.label ?? "<nil>" })
    r.record("displayStyle", mirror.displayStyle.map { "\($0)" } ?? "nil")
}
