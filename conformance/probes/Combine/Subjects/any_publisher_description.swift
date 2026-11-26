// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the description of an AnyPublisher.
import Combine
import ProbeKit

func probe_Combine_Subjects_any_publisher_description(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    let log = Log()
    let erased = AnyPublisher<Int, Never>(Just<Int>(1))
    r.record("description", erased.description)
    withExtendedLifetime(log) {}
}
