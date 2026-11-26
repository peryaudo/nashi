// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether send(_:) after a failure changes value of a CurrentValueSubject.
import Combine
import ProbeKit

func probe_Combine_Subjects_current_value_value_after_send_after_failure(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    struct Failed: Error, Equatable {
        var code: Int
    }
    let log = Log()
    let subject = CurrentValueSubject<Int, Failed>(0)
    subject.send(completion: .failure(Failed(code: 7)))
    subject.send(1)
    r.record("value", subject.value)
    withExtendedLifetime(log) {}
}
