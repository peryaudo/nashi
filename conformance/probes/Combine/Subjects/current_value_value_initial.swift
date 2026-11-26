// SPDX-License-Identifier: Apache-2.0
// value of a new CurrentValueSubject is the value it was created with.
import Combine
import ProbeKit

func probe_Combine_Subjects_current_value_value_initial(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    let log = Log()
    let subject = CurrentValueSubject<Int, Never>(0)
    r.record("value", subject.value)
    withExtendedLifetime(log) {}
}
