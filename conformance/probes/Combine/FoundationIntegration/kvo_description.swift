// SPDX-License-Identifier: Apache-2.0
// Spec memo K10.
import Foundation
import Dispatch
import Combine
import ProbeKit

private final class ObservedDescription: NSObject, @unchecked Sendable {
    #if canImport(ObjectiveC)
    @objc dynamic var value: Int = 0
    #else
    dynamic var value: Int = 0
    #endif
}

func probe_Combine_FoundationIntegration_kvo_description(_ r: Recorder) {
    let subject = ObservedDescription()
    final class Stream: TextOutputStream {
            var text = ""
            func write(_ string: String) { text += string }
        }
        let stream = Stream()
        let token = subject.publisher(for: \.value).print("x", to: stream).sink { _ in }
        let lines = stream.text.split(separator: "\n").filter { $0.contains("receive subscription:") }
        r.record("subscription", lines.map(String.init))
        withExtendedLifetime(token) {}
}
