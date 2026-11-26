// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether objectWillChange emits before or after the $ publisher of the property that is set.
// The public set observes the same behavior with other inputs in observable_object_order_with_property_publisher.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_order_with_property_publisher_other(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    final class Model: ObservableObject {
        @Published var number: String
        init(_ number: String) {
            self.number = number
        }
    }
    let log = Log()
    let model = Model("x")
    let changes = model.objectWillChange.sink { _ in log.events.append("objectWillChange") }
    let values = model.$number.sink { log.events.append("received \($0)") }
    log.events.append("set")
    model.number = "y"
    r.record("events", log.events)
    withExtendedLifetime((changes, values)) {}
}
