// SPDX-License-Identifier: Apache-2.0
// Before the completion the object property is the object the subscriber was made with.
import Combine
import ProbeKit

func probe_Combine_Sink_assign_object_before_completion(_ r: Recorder) {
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
    let assign = Subscribers.Assign<Target, Int>(object: target, keyPath: \Target.number)
    r.record("same before subscription", assign.object === target)
    assign.receive(subscription: Sn(log, "subscription"))
    _ = assign.receive(4)
    r.record("same after value", assign.object === target)
}
