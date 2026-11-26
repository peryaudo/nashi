// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the result of eraseToAnyPublisher() keeps the subject alive.
import Combine
import ProbeKit

func probe_Combine_Subjects_erase_keeps_subject_alive(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    let log = Log()
    var subject: CurrentValueSubject<Int, Never>? = CurrentValueSubject<Int, Never>(0)
    weak var weakSubject: CurrentValueSubject<Int, Never>?
    weakSubject = subject
    let erased = subject!.eraseToAnyPublisher()
    subject = nil
    r.record("subject alive", weakSubject != nil)
    withExtendedLifetime(erased) {}
    withExtendedLifetime(log) {}
}
