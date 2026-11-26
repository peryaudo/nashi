// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the playground description of an AnyPublisher is a string equal to its description.
// The public set observes the same behavior with other inputs in any_publisher_playground_description.
import Combine
import ProbeKit

func probe_Combine_Subjects_any_publisher_playground_description_other(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    let log = Log()
    let erased = AnyPublisher<String, Never>(Just<String>("a"))
    let playground = erased.playgroundDescription
    r.record("is a string", playground is String)
    r.record("equals description", (playground as? String) == erased.description)
    withExtendedLifetime(log) {}
}
