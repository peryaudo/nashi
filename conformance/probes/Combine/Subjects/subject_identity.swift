// SPDX-License-Identifier: Apache-2.0
// A Subject is an object: two references to one subject are identical and two subjects are not.
import Combine
import ProbeKit

func probe_Combine_Subjects_subject_identity(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    let log = Log()
    let subject = PassthroughSubject<Int, Never>()
    let same = subject
    let other = PassthroughSubject<Int, Never>()
    r.record("same reference", subject === same)
    r.record("other subject", subject === other)
    r.record("identifier of the object", CombineIdentifier(subject) == CombineIdentifier(same))
    withExtendedLifetime(log) {}
}
