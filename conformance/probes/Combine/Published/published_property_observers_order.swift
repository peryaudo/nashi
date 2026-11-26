// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: where the willSet and didSet observers of the property itself run relative to the publication, and what the property reads in each.
import Combine
import ProbeKit

func probe_Combine_Published_published_property_observers_order(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    final class Model {
        let log: Log
        @Published var number: Int {
            willSet { log.events.append("willSet \(newValue), property \(number)") }
            didSet { log.events.append("didSet \(oldValue), property \(number)") }
        }
        init(_ log: Log, _ number: Int) {
            self.log = log
            self.number = number
        }
    }
    let log = Log()
    let model = Model(log, 1)
    let cancellable = model.$number.sink { [unowned model] in
        log.events.append("received \($0), property \(model.number)")
    }
    log.events.append("set")
    model.number = 2
    r.record("events", log.events)
    withExtendedLifetime(cancellable) {}
}
