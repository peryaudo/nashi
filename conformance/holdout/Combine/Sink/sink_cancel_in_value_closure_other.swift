// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what a sink does with later values and the completion when its value closure cancels it.
// The public set observes the same behavior with other inputs in sink_cancel_in_value_closure.
import Combine
import ProbeKit

func probe_Combine_Sink_sink_cancel_in_value_closure_other(_ r: Recorder) {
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
    final class Holder {
        var cancel: () -> Void = {}
    }
    let log = Log()
    let holder = Holder()
    let sink = Subscribers.Sink<Int, Never>(
        receiveCompletion: { log.events.append(name($0)) },
        receiveValue: {
            log.events.append("value \($0)")
            if $0 == 10 { holder.cancel() }
        })
    holder.cancel = { sink.cancel() }
    sink.receive(subscription: Sn(log, "subscription"))
    for value in [10, 20, 30, 40] {
        _ = sink.receive(value)
    }
    sink.receive(completion: .finished)
    holder.cancel = {}
    r.record("events", log.events)
}
