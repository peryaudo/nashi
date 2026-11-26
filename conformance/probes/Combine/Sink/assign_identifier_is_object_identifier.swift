// SPDX-License-Identifier: Apache-2.0
// An assign subscriber is a class, so its identifier is the one made of the object.
import Combine
import ProbeKit

func probe_Combine_Sink_assign_identifier_is_object_identifier(_ r: Recorder) {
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
    r.record("equal", assign.combineIdentifier == CombineIdentifier(assign))
    let other = Subscribers.Assign<Target, Int>(object: target, keyPath: \Target.number)
    r.record("distinct", assign.combineIdentifier != other.combineIdentifier)
    _ = log
}
