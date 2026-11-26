// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: how the text of an assign subscriber relates to the name of its root type; the text itself names a type local to the probe and is not recorded.
import Combine
import ProbeKit

func probe_Combine_Sink_assign_description_local_type(_ r: Recorder) {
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
    let description = assign.description
    r.record("is Assign", description == "Assign")
    r.record("starts with Assign", description.hasPrefix("Assign"))
    r.record("names the root", description.contains("Target"))
    r.record("names the input", description.contains("Int"))
    r.record("names the property", description.contains("number"))
    r.record("interpolation is description", "\(assign)" == description)
    _ = log
}
