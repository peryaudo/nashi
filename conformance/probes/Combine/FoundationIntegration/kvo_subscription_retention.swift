// SPDX-License-Identifier: Apache-2.0
// Spec memo K11.
import Foundation
import Dispatch
import Combine
import ProbeKit

private final class ObservedSubscriptionRetention: NSObject, @unchecked Sendable {
    #if canImport(ObjectiveC)
    @objc dynamic var value: Int = 0
    #else
    dynamic var value: Int = 0
    #endif
}

func probe_Combine_FoundationIntegration_kvo_subscription_retention(_ r: Recorder) {
    weak var observed: ObservedSubscriptionRetention?
    #if canImport(ObjectiveC)
    let owner = autoreleasepool {
        let subject = ObservedSubscriptionRetention()
        observed = subject
        return subject.publisher(for: \.value).sink { _ in }
    }
    #else
    let owner = { () -> AnyCancellable in
        let subject = ObservedSubscriptionRetention()
        observed = subject
        return subject.publisher(for: \.value).sink { _ in }
    }()
    #endif
    withExtendedLifetime(owner) { r.record("retained", observed != nil) }
}
