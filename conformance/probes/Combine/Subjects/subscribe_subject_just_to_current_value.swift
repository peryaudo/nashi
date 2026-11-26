// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether Just attached to a CurrentValueSubject without subscribers changes its value.
import Combine
import ProbeKit

func probe_Combine_Subjects_subscribe_subject_just_to_current_value(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    let log = Log()
    let subject = CurrentValueSubject<Int, Never>(0)
    let cancellable = Just<Int>(1).subscribe(subject)
    r.record("value", subject.value)
    withExtendedLifetime(log) {}
    withExtendedLifetime(cancellable) {}
}
