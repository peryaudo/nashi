// SPDX-License-Identifier: Apache-2.0
// An assign subscriber holds its object until the completion and lets go of it then.
import Combine
import ProbeKit

func probe_Combine_Sink_assign_releases_object_on_completion(_ r: Recorder) {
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
    weak var weakTarget: Target?
    func make() -> Subscribers.Assign<Target, Int> {
        let target = Target()
        weakTarget = target
        return Subscribers.Assign<Target, Int>(object: target, keyPath: \Target.number)
    }
    let assign = make()
    assign.receive(subscription: Sn(log, "subscription"))
    r.record("alive before", weakTarget != nil)
    assign.receive(completion: .finished)
    r.record("alive after", weakTarget != nil)
    withExtendedLifetime(assign) {}
}
