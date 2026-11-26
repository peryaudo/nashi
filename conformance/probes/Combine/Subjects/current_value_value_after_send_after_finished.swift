// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether send(_:) after .finished still changes value of a CurrentValueSubject.
import Combine
import ProbeKit

func probe_Combine_Subjects_current_value_value_after_send_after_finished(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    let log = Log()
    let subject = CurrentValueSubject<Int, Never>(0)
    subject.send(1)
    subject.send(completion: .finished)
    subject.send(2)
    r.record("value", subject.value)
    withExtendedLifetime(log) {}
}
