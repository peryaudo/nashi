// SPDX-License-Identifier: Apache-2.0
// Spec memo K7.
import Foundation
import Dispatch
import Combine
import ProbeKit

private final class ObservedDidChange: NSObject, @unchecked Sendable {
    #if canImport(ObjectiveC)
    @objc dynamic var value: Int = 0
    #else
    dynamic var value: Int = 0
    #endif
}

func probe_Combine_FoundationIntegration_kvo_did_change(_ r: Recorder) {
    let subject = ObservedDidChange()
    var count = 0
    let token = subject.publisher(for: \.value).didChange().sink { _ in count += 1 }
    subject.value = 1
    subject.value = 2
    r.record("count", count)
    withExtendedLifetime(token) {}
}
