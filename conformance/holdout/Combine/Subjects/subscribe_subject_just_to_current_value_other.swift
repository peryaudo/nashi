// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether Just attached to a CurrentValueSubject without subscribers changes its value.
// The public set observes the same behavior with other inputs in subscribe_subject_just_to_current_value.
import Combine
import ProbeKit

func probe_Combine_Subjects_subscribe_subject_just_to_current_value_other(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    let log = Log()
    let subject = CurrentValueSubject<String, Never>("z")
    let cancellable = Just<String>("a").subscribe(subject)
    r.record("value", subject.value)
    withExtendedLifetime(log) {}
    withExtendedLifetime(cancellable) {}
}
