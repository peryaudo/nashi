// SPDX-License-Identifier: Apache-2.0
// A sink stored with store(in:) is cancelled when the set lets it go.
import Combine
import ProbeKit

func probe_Combine_Sink_cancellable_store_sink(_ r: Recorder) {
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
    var set = Set<AnyCancellable>()
    sink.store(in: &set)
    log.events.append("stored \(set.count)")
    set.removeAll()
    log.events.append("emptied")
    r.record("events", log.events)
}
