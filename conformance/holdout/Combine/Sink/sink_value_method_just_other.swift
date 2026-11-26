// SPDX-License-Identifier: Apache-2.0
// sink(receiveValue:) on Just runs the closure with the value before it returns.
// The public set observes the same behavior with other inputs in sink_value_method_just.
import Combine
import ProbeKit

func probe_Combine_Sink_sink_value_method_just_other(_ r: Recorder) {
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
    let log = Log()
    let cancellable = Just<String>("x").sink(receiveValue: { log.events.append("value \($0)") })
    log.events.append("returned")
    r.record("events", log.events)
    withExtendedLifetime(cancellable) {}
}
