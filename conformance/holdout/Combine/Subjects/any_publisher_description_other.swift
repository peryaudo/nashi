// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the description of an AnyPublisher.
// The public set observes the same behavior with other inputs in any_publisher_description.
import Combine
import ProbeKit

func probe_Combine_Subjects_any_publisher_description_other(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    let log = Log()
    let erased = AnyPublisher<String, Never>(Just<String>("a"))
    r.record("description", erased.description)
    withExtendedLifetime(log) {}
}
