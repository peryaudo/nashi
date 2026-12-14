// SPDX-License-Identifier: Apache-2.0
// Spec memo K11.
import Foundation
import Dispatch
import Combine
import ProbeKit

private final class ObservedPublisherRetention: NSObject, @unchecked Sendable {
    #if canImport(ObjectiveC)
    @objc dynamic var value: Int = 0
    #else
    dynamic var value: Int = 0
    #endif
}

func probe_Combine_FoundationIntegration_kvo_publisher_retention(_ r: Recorder) {
    weak var observed: ObservedPublisherRetention?
    #if canImport(ObjectiveC)
    let owner = autoreleasepool {
        let subject = ObservedPublisherRetention()
        observed = subject
        return subject.publisher(for: \.value)
    }
    #else
    let owner = { () -> NSObject.KeyValueObservingPublisher<ObservedPublisherRetention, Int> in
        let subject = ObservedPublisherRetention()
        observed = subject
        return subject.publisher(for: \.value)
    }()
    #endif
    withExtendedLifetime(owner) { r.record("retained", observed != nil) }
}
