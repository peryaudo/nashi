// SPDX-License-Identifier: Apache-2.0
// An assign subscriber writes through a key path of two components.
import Combine
import ProbeKit

func probe_Combine_Sink_assign_nested_key_path(_ r: Recorder) {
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
    final class Inner {
        var count = 0
    }
    final class Outer {
        var inner = Inner()
    }
    let log = Log()
    let outer = Outer()
    let assign = Subscribers.Assign<Outer, Int>(object: outer, keyPath: \Outer.inner.count)
    assign.receive(subscription: Sn(log, "subscription"))
    _ = assign.receive(31)
    r.record("count", outer.inner.count)
}
