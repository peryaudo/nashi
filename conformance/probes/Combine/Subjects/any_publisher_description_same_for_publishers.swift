// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the description of an AnyPublisher depends on the publisher it wraps or on its own types.
import Combine
import ProbeKit

func probe_Combine_Subjects_any_publisher_description_same_for_publishers(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    struct Failed: Error, Equatable {
        var code: Int
    }
    let log = Log()
    let first = AnyPublisher<Int, Never>(Just<Int>(1))
    let second = AnyPublisher<Int, Never>(Empty<Int, Never>())
    let third = AnyPublisher<[Int], Failed>(PassthroughSubject<[Int], Failed>())
    r.record("same for another wrapped publisher", first.description == second.description)
    r.record("same for other types", first.description == third.description)
    r.record("interpolation gives the description", "\(first)" == first.description)
    withExtendedLifetime(log) {}
}
