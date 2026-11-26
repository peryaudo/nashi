// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether send(_:) after .finished still changes value of a CurrentValueSubject.
// The public set observes the same behavior with other inputs in current_value_value_after_send_after_finished.
import Combine
import ProbeKit

func probe_Combine_Subjects_current_value_value_after_send_after_finished_other(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    let log = Log()
    let subject = CurrentValueSubject<String, Never>("z")
    subject.send("a")
    subject.send(completion: .finished)
    subject.send("b")
    r.record("value", subject.value)
    withExtendedLifetime(log) {}
}
