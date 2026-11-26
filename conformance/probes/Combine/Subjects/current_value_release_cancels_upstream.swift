// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a CurrentValueSubject cancels a subscription it was sent when the subject is deallocated.
import Combine
import ProbeKit

func probe_Combine_Subjects_current_value_release_cancels_upstream(_ r: Recorder) {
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
    let log = Log()
    var subject: CurrentValueSubject<Int, Never>? = CurrentValueSubject<Int, Never>(0)
    subject?.send(subscription: Sn(log, "upstream"))
    r.record("while the subject lives", log.events)
    subject = nil
    r.record("after the subject is gone", log.events)
}
