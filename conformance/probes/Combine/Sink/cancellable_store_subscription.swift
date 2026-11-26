// SPDX-License-Identifier: Apache-2.0
// A subscription stored with store(in:) is cancelled, and never requested, when the array lets it go.
import Combine
import ProbeKit

func probe_Combine_Sink_cancellable_store_subscription(_ r: Recorder) {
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
    var list: [AnyCancellable] = []
    Sn(log, "subscription").store(in: &list)
    log.events.append("stored \(list.count)")
    list.removeAll()
    log.events.append("emptied")
    r.record("events", log.events)
}
