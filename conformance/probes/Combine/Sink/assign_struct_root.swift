// SPDX-License-Identifier: Apache-2.0
// The root of an assign subscriber may be a structure whose key path goes through a class.
import Combine
import ProbeKit

func probe_Combine_Sink_assign_struct_root(_ r: Recorder) {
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
    final class Box {
        var value = 0
    }
    struct Wrapper {
        let box = Box()
    }
    let log = Log()
    let wrapper = Wrapper()
    let assign = Subscribers.Assign<Wrapper, Int>(object: wrapper, keyPath: \Wrapper.box.value)
    assign.receive(subscription: Sn(log, "subscription"))
    _ = assign.receive(17)
    r.record("value", wrapper.box.value)
    r.record("object is set", assign.object != nil)
}
