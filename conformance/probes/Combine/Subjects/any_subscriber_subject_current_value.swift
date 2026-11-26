// SPDX-License-Identifier: Apache-2.0
// A value given to an AnySubscriber made of a CurrentValueSubject becomes the subject's value.
import Combine
import ProbeKit

func probe_Combine_Subjects_any_subscriber_subject_current_value(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    let log = Log()
    let subject = CurrentValueSubject<Int, Never>(0)
    let erased = AnySubscriber<Int, Never>(subject)
    _ = erased.receive(1)
    r.record("value", subject.value)
    withExtendedLifetime(log) {}
}
