// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether an AnyPublisher keeps the subject it wraps alive.
import Combine
import ProbeKit

func probe_Combine_Subjects_any_publisher_keeps_subject_alive(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    let log = Log()
    var subject: PassthroughSubject<Int, Never>? = PassthroughSubject<Int, Never>()
    weak var weakSubject: PassthroughSubject<Int, Never>?
    weakSubject = subject
    let erased = AnyPublisher<Int, Never>(subject!)
    subject = nil
    r.record("subject alive", weakSubject != nil)
    withExtendedLifetime(erased) {}
    withExtendedLifetime(log) {}
}
