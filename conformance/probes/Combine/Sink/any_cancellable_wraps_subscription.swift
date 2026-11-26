// SPDX-License-Identifier: Apache-2.0
// A cancellable made of a subscription cancels it and requests nothing.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_wraps_subscription(_ r: Recorder) {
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
    let cancellable = AnyCancellable(Sn(log, "subscription"))
    cancellable.cancel()
    r.record("events", log.events)
}
