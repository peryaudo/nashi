// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether setting value after .finished changes value of a CurrentValueSubject.
import Combine
import ProbeKit

func probe_Combine_Subjects_current_value_value_set_after_finished(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    let log = Log()
    let subject = CurrentValueSubject<Int, Never>(0)
    subject.send(completion: .finished)
    subject.value = 1
    r.record("value", subject.value)
    withExtendedLifetime(log) {}
}
