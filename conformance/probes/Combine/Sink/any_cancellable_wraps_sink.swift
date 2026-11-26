// SPDX-License-Identifier: Apache-2.0
// A cancellable made of a sink cancels the subscription of the sink.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_wraps_sink(_ r: Recorder) {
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
    let sink = Subscribers.Sink<Int, Never>(receiveCompletion: { _ in }, receiveValue: { _ in })
    sink.receive(subscription: Sn(log, "subscription"))
    let cancellable = AnyCancellable(sink)
    cancellable.cancel()
    r.record("events", log.events)
}
