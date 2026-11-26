// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether objectWillChange emits, and in which order, when the $ publisher was subscribed before objectWillChange was first read.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_property_subscribed_first(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    final class Model: ObservableObject {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let log = Log()
    let model = Model(1)
    let values = model.$number.sink { log.events.append("received \($0)") }
    let changes = model.objectWillChange.sink { _ in log.events.append("objectWillChange") }
    log.events.append("set")
    model.number = 2
    r.record("events", log.events)
    withExtendedLifetime((changes, values)) {}
}
