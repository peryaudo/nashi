// SPDX-License-Identifier: Apache-2.0
// Spec memo K12.
import Foundation
import Dispatch
import Combine
import ProbeKit

private final class ObservedEquality: NSObject, @unchecked Sendable {
    #if canImport(ObjectiveC)
    @objc dynamic var value: Int = 0
    #else
    dynamic var value: Int = 0
    #endif
}

func probe_Combine_FoundationIntegration_kvo_equality(_ r: Recorder) {
    let subject = ObservedEquality()
    let other = ObservedEquality()
    let publisher = subject.publisher(for: \.value)
    r.record("same", publisher == subject.publisher(for: \.value))
    r.record("other options", publisher == subject.publisher(for: \.value, options: []))
    r.record("other object", publisher == other.publisher(for: \.value))
}
