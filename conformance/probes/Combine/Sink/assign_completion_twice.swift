// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what a second completion does to an assign subscriber.
import Combine
import ProbeKit

func probe_Combine_Sink_assign_completion_twice(_ r: Recorder) {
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
    assign.receive(subscription: Sn(log, "subscription"))
    assign.receive(completion: .finished)
    assign.receive(completion: .finished)
    r.record("object is nil", assign.object == nil)
    r.record("events", log.events)
}
