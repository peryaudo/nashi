// SPDX-License-Identifier: Apache-2.0
// The result of eraseToAnyPublisher() on a subject cannot be cast back to the subject's type.
import Combine
import ProbeKit

func probe_Combine_Subjects_erase_hides_type(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    let log = Log()
    let subject = PassthroughSubject<Int, Never>()
    let plain: Any = subject
    let erased: Any = subject.eraseToAnyPublisher()
    r.record("subject casts to its type", plain is PassthroughSubject<Int, Never>)
    r.record("erased casts to the subject type", erased is PassthroughSubject<Int, Never>)
    r.record("erased is an AnyPublisher", erased is AnyPublisher<Int, Never>)
    withExtendedLifetime(log) {}
}
