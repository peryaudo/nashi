// SPDX-License-Identifier: Apache-2.0
// The keyPath and object properties of an assign subscriber can be used together to write the property by hand.
import Combine
import ProbeKit

func probe_Combine_Sink_assign_key_path_writes_object(_ r: Recorder) {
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
    assign.object?[keyPath: assign.keyPath] = 4
    r.record("value", target.number)
    r.record("sets", target.sets)
    _ = log
}
