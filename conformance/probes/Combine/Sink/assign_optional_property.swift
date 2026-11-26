// SPDX-License-Identifier: Apache-2.0
// An assign subscriber of an optional input writes nil and values.
import Combine
import ProbeKit

func probe_Combine_Sink_assign_optional_property(_ r: Recorder) {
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
    final class Target {
        var number = 0 { didSet { sets += 1 } }
        var label = "" { didSet { sets += 1 } }
        var maybe: Int? = nil
        var sets = 0
    }
    let log = Log()
    let target = Target()
    let assign = Subscribers.Assign<Target, Int?>(object: target, keyPath: \Target.maybe)
    assign.receive(subscription: Sn(log, "subscription"))
    _ = assign.receive(5)
    r.record("after value", target.maybe)
    _ = assign.receive(nil)
    r.record("after nil", target.maybe)
}
