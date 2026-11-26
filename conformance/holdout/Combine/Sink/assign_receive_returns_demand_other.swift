// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the demand an assign subscriber returns from receive(_:).
// The public set observes the same behavior with other inputs in assign_receive_returns_demand.
import Combine
import ProbeKit

func probe_Combine_Sink_assign_receive_returns_demand_other(_ r: Recorder) {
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
    func text(_ demand: Subscribers.Demand) -> String {
        demand.max.map { String($0) } ?? "unlimited"
    }
    let log = Log()
    let target = Target()
    let assign = Subscribers.Assign<Target, String>(object: target, keyPath: \Target.label)
    assign.receive(subscription: Sn(log, "subscription"))
    let first = assign.receive("p")
    let second = assign.receive("q")
    r.record("first", text(first))
    r.record("second", text(second))
    r.record("events", log.events)
}
