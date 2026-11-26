// SPDX-License-Identifier: Apache-2.0
// assign(to:on:) writes each value of a PassthroughSubject to the property.
import Combine
import ProbeKit

func probe_Combine_Subjects_passthrough_assign(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    final class Target {
        var value: Int = 4
        var history: [Int] = []
        var latest: Int {
            get { value }
            set {
                value = newValue
                history.append(newValue)
            }
        }
    }
    let log = Log()
    let subject = PassthroughSubject<Int, Never>()
    let target = Target()
    let cancellable = subject.assign(to: \.latest, on: target)
    subject.send(1)
    subject.send(2)
    r.record("history", target.history)
    r.record("value", target.value)
    withExtendedLifetime(cancellable) {}
    withExtendedLifetime(log) {}
}
